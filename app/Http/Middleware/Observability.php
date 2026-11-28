<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Context;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Prometheus\CollectorRegistry;
use Symfony\Component\HttpFoundation\Response;
use Throwable;

/**
 * One middleware for the three observability jobs on the web tier:
 *  1. Correlation ID: reuse the incoming X-Correlation-ID (set by nginx) or create one,
 *     store it in Laravel's Context so every log line, outgoing HTTP call and queued job carries it.
 *  2. Metrics: request count + duration histogram, labelled by method / route / status.
 *  3. One structured "http_request" log line per request.
 *
 * Replaces AddInstanceHeader (it also sets X-Served-By).
 */
class Observability
{
    public function __construct(private readonly CollectorRegistry $registry) {}

    public function handle(Request $request, Closure $next): Response
    {
        $cid = $this->correlationId($request);
        $instance = env('APP_INSTANCE', gethostname());

        Context::add('correlation_id', $cid);
        $request->headers->set('X-Correlation-ID', $cid);

        $start = hrtime(true);
        $response = $next($request);
        $seconds = (hrtime(true) - $start) / 1e9;

        $response->headers->set('X-Correlation-ID', $cid);
        $response->headers->set('X-Served-By', $instance);

        // Don't measure or log the scrape endpoint itself (Prometheus hits it every 5 s).
        if (! $request->is('internal/metrics')) {
            $route = $request->route()?->uri() ?? 'unmatched';   // route pattern, not the raw URL: keeps labels low-cardinality

            $this->record($request, $response, $route, $seconds);

            // Path only, never the query string (it can carry tokens).
            Log::info('http_request', [
                'method' => $request->method(),
                'path' => $request->getPathInfo(),
                'route' => $route,
                'status' => $response->getStatusCode(),
                'duration_ms' => round($seconds * 1000, 1),
            ]);
        }

        return $response;
    }

    private function correlationId(Request $request): string
    {
        $incoming = (string) $request->header('X-Correlation-ID', '');

        // Accept only a safe shape so a client can't inject junk into our logs.
        if (preg_match('/^[A-Za-z0-9._-]{1,64}$/', $incoming) === 1) {
            return $incoming;
        }

        return (string) Str::uuid();
    }

    private function record(Request $request, Response $response, string $route, float $seconds): void
    {
        try {
            $this->registry
                ->getOrRegisterCounter('app', 'http_requests_total', 'HTTP requests handled', ['method', 'route', 'status'])
                ->inc([$request->method(), $route, (string) $response->getStatusCode()]);

            $this->registry
                ->getOrRegisterHistogram(
                    'app',
                    'http_request_duration_seconds',
                    'HTTP request duration in seconds',
                    ['method', 'route'],
                    [0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10],
                )
                ->observe($seconds, [$request->method(), $route]);
        } catch (Throwable $e) {
            // Metrics must never break a real request.
            Log::warning('metrics_record_failed', ['error' => $e->getMessage()]);
        }
    }
}
