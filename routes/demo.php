<?php

use App\Models\Product;
use App\Models\User;
use App\Services\Inventory\InventoryException;
use App\Services\Orders\CreateOrderService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

$who = fn () => env('APP_INSTANCE', gethostname());

Route::prefix('demo')->group(function () use ($who) {

    Route::get('session', function (Request $request) use ($who) {
        return [
            'instance'   => $who(),
            'session_id' => substr($request->session()->getId(), 0, 8),
            'hits'       => $request->session()->increment('hits'),
        ];
    });

    Route::get('cache/put', function () use ($who) {
        Cache::put('demo-key', $who(), 600);

        return ['instance' => $who(), 'wrote' => $who()];
    });

    Route::get('cache/get', fn () => [
        'instance' => $who(),
        'value'    => Cache::get('demo-key', 'MISSING'),
    ]);

    Route::get('file/put', function () use ($who) {
        Storage::disk('public')->put('demo/upload-test.txt', 'written by '.$who());

        return ['instance' => $who(), 'wrote' => 'demo/upload-test.txt'];
    });

    Route::get('file/get', fn () => [
        'instance' => $who(),
        'exists'   => Storage::disk('public')->exists('demo/upload-test.txt'),
    ]);

    Route::get('dispatch/{count?}', function (int $count = 30) {
        foreach (range(1, $count) as $n) {
            dispatch(function () use ($n) {
                Log::info("DEMO job {$n} processed by ".env('APP_INSTANCE', gethostname()));
                sleep(1);
            });
        }

        return ['dispatched' => $count];
    });

    Route::get('error', fn () => abort(500, 'Intentional demo error'));

    Route::get('log-test', function () {
        Log::info(
            'login attempt token=abc123secret Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.abcdefghij',
            ['email' => 'user@example.com', 'password' => 'hunter2', 'api_token' => 'xyz-789', 'nested' => ['secret' => 's3cr3t']],
        );

        return ['logged' => true];
    });

    Route::get('orders/{count?}', function (CreateOrderService $orders, int $count = 10) {
        abort_unless(app()->environment('local'), 404);

        $count = max(1, min($count, 100));
        $user = User::query()->firstOrFail();
        $product = Product::query()->firstOrFail();

        $created = [];

        foreach (range(1, $count) as $i) {
            try {
                $order = $orders->create($user, [
                    ['product_id' => $product->id, 'quantity' => 1],
                ]);
            } catch (InventoryException $e) {
                return response()->json([
                    'created' => $created,
                    'stopped' => $e->getMessage(),
                ], 422);
            }

            $created[] = $order->id;
        }

        return [
            'recipient'  => $user->email,
            'product_id' => $product->id,
            'created'    => $created,
        ];
    });
});
