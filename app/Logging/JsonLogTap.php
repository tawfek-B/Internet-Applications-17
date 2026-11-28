<?php

namespace App\Logging;

use Illuminate\Log\Logger;
use Illuminate\Support\Facades\Context;
use Monolog\Formatter\JsonFormatter;
use Monolog\Handler\FormattableHandlerInterface;
use Monolog\LogRecord;
use Throwable;

/**
 * Turns a log channel into structured JSON (one object per line) and:
 *  - adds correlation_id / instance / service to every record
 *  - redacts secrets (passwords, tokens, Authorization headers, JWTs) before anything is written
 */
class JsonLogTap
{
    /** Any context/extra key containing one of these words is masked. */
    private const SENSITIVE_KEYS = [
        'password', 'passwd', 'secret', 'token', 'authorization', 'api_key', 'apikey',
        'jwt', 'cookie', 'credit_card', 'card_number', 'cvv', 'app_key',
    ];

    public function __invoke(Logger $logger): void
    {
        $monolog = $logger->getLogger();

        foreach ($monolog->getHandlers() as $handler) {
            if ($handler instanceof FormattableHandlerInterface) {
                $handler->setFormatter(new JsonFormatter(JsonFormatter::BATCH_MODE_JSON, true));
            }
        }

        $monolog->pushProcessor(fn (LogRecord $record): LogRecord => $this->process($record));
    }

    private function process(LogRecord $record): LogRecord
    {
        $extra = $record->extra;
        $extra['correlation_id'] = $this->correlationId();
        $extra['instance'] = env('APP_INSTANCE', gethostname());
        $extra['service'] = 'laravel';

        return $record->with(
            message: $this->scrubString($record->message),
            context: $this->scrub($record->context),
            extra: $this->scrub($extra),
        );
    }

    private function correlationId(): ?string
    {
        try {
            return Context::get('correlation_id');
        } catch (Throwable) {
            return null;
        }
    }

    private function scrub(array $data): array
    {
        foreach ($data as $key => $value) {
            if (is_string($key) && $this->isSensitiveKey($key)) {
                $data[$key] = '[REDACTED]';
            } elseif (is_array($value)) {
                $data[$key] = $this->scrub($value);
            } elseif (is_string($value)) {
                $data[$key] = $this->scrubString($value);
            }
        }

        return $data;
    }

    private function isSensitiveKey(string $key): bool
    {
        $key = strtolower($key);

        foreach (self::SENSITIVE_KEYS as $needle) {
            if (str_contains($key, $needle)) {
                return true;
            }
        }

        return false;
    }

    /** Catches secrets that sit inside free text (messages, SQL errors, URLs). */
    private function scrubString(string $text): string
    {
        // "Authorization: Bearer abc.def.ghi"
        $text = preg_replace('/(Bearer\s+)[A-Za-z0-9\-._~+\/=]+/i', '$1[REDACTED]', $text) ?? $text;

        // password=..., token: "...", api_key=..., secret=...
        $text = preg_replace(
            '/((?:password|passwd|secret|token|api[_-]?key)["\']?\s*[:=]\s*["\']?)[^\s"\',&}]+/i',
            '$1[REDACTED]',
            $text,
        ) ?? $text;

        // Anything shaped like a JWT
        $text = preg_replace('/eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}/', '[REDACTED_JWT]', $text) ?? $text;

        return $text;
    }
}
