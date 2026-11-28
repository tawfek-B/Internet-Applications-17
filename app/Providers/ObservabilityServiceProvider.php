<?php

namespace App\Providers;

use Illuminate\Support\Facades\Context;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\ServiceProvider;
use Prometheus\CollectorRegistry;
use Prometheus\RenderTextFormat;
use Prometheus\Storage\Redis as PrometheusRedis;

class ObservabilityServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // Metrics are stored in Redis (not in PHP memory), so they survive across the
        // artisan-serve worker processes. The key prefix is per instance, so each
        // instance exposes only its own numbers and Prometheus labels them by target.
        $this->app->singleton(CollectorRegistry::class, function () {
            PrometheusRedis::setPrefix('PROM_'.env('APP_INSTANCE', gethostname()).'_');

            $options = [
                'host' => env('REDIS_HOST', 'redis'),
                'port' => (int) env('REDIS_PORT', 6379),
            ];

            if ($password = env('REDIS_PASSWORD')) {
                $options['password'] = $password;
            }

            return new CollectorRegistry(new PrometheusRedis($options));
        });
    }

    public function boot(): void
    {
        // Correlation ID travels to the inventory service on every outgoing Http:: call.
        Http::globalRequestMiddleware(function ($request) {
            $id = Context::get('correlation_id');

            return $id ? $request->withHeader('X-Correlation-ID', (string) $id) : $request;
        });

        // Scrape endpoint. Registered here (no web/api group): no session, no auth.
        // nginx returns 404 for /internal/*, so only containers on the network reach it.
        Route::get('/internal/metrics', function (CollectorRegistry $registry) {
            return response(
                (new RenderTextFormat)->render($registry->getMetricFamilySamples()),
                200,
                ['Content-Type' => RenderTextFormat::MIME_TYPE],
            );
        });
    }
}
