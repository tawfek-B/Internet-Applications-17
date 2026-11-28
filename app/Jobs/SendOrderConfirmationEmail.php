<?php

namespace App\Jobs;

use App\Mail\OrderConfirmationMail;
use App\Models\Order;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Context;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

class SendOrderConfirmationEmail implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;
    public array $backoff = [10, 30, 60];

    /** Correlation ID of the HTTP request that created the order; restored inside the worker. */
    public ?string $correlationId = null;

    public function __construct(public Order $order)
    {
        // CreateOrderService fires OrderCreated INSIDE its DB transaction. Without this,
        // the job reaches RabbitMQ before the order is committed, a worker picks it up
        // instantly, can't find the order row, and the email is silently lost.
        // With it, the push to RabbitMQ is held back until the transaction commits.
        $this->afterCommit();

        $this->correlationId = Context::get('correlation_id');
    }

    public function handle(): void
    {
        // Every log line this worker writes for this job now carries the same ID as the request.
        if ($this->correlationId) {
            Context::add('correlation_id', $this->correlationId);
        }

        $orderId = $this->order->id;
        $sentKey = "order-confirmation-sent:{$orderId}";
        $worker = env('APP_INSTANCE', gethostname());

        // Redis lock (shared by all workers): two workers can never handle
        // the same order's email at the same moment.
        $lock = Cache::lock("order-confirmation-lock:{$orderId}", 120);

        if (! $lock->get()) {
            $this->release(5);

            return;
        }

        try {
            // Idempotency guard: RabbitMQ delivers at-least-once, so a redelivered
            // or double-dispatched job must not send the email a second time.
            if (Cache::has($sentKey)) {
                Log::info("order-email skipped-duplicate order={$orderId} worker={$worker}");

                return;
            }

            Mail::to($this->order->user->email)
                ->send(new OrderConfirmationMail($this->order));

            Cache::put($sentKey, true, now()->addDays(7));

            Log::info("order-email sent order={$orderId} worker={$worker}");
        } finally {
            $lock->release();
        }
    }
}
