<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Validator;

class DeepSeekController extends Controller
{
    private const DEEPSEEK_API_URL = 'https://api.deepseek.com/v1/chat/completions';

    /**
     * Proxy chat request to DeepSeek API with async processing
     */
    public function chat(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'messages' => 'required|array|min:1',
            'messages.*.role' => 'required|string|in:system,user,assistant',
            'messages.*.content' => 'required|string',
            'model' => 'string|in:deepseek-chat,deepseek-coder',
            'temperature' => 'numeric|between:0,2',
            'max_tokens' => 'integer|min:1|max:4096',
            'stream' => 'boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation errors',
                'errors' => $validator->errors()
            ], 422);
        }

        // Rate limiting disabled for DeepSeek API

        try {
            // Prepare request data
            $requestData = $this->prepareRequestData($request);
            
            // Rate limiting disabled for DeepSeek API

            // Make async HTTP request to DeepSeek API
            $response = $this->makeAsyncRequest($requestData);

            if (!$response->successful()) {
                Log::error('DeepSeek API Error', [
                    'status' => $response->status(),
                    'body' => $response->body(),
                    'client_ip' => $request->ip()
                ]);

                return response()->json([
                    'success' => false,
                    'message' => 'DeepSeek API error',
                    'error' => $response->json() ?? 'Unknown error'
                ], $response->status());
            }

            $responseData = $response->json();

            return response()->json([
                'success' => true,
                'data' => $responseData,
                'usage' => $responseData['usage'] ?? null,
                'model' => $responseData['model'] ?? 'deepseek-chat'
            ]);

        } catch (\Exception $e) {
            Log::error('DeepSeek Proxy Error', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'client_ip' => $request->ip()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Internal server error',
                'error' => 'An error occurred while processing your request'
            ], 500);
        }
    }

    /**
     * Stream chat request to DeepSeek API for real-time responses
     */
    public function streamChat(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'messages' => 'required|array|min:1',
            'messages.*.role' => 'required|string|in:system,user,assistant',
            'messages.*.content' => 'required|string',
            'model' => 'string|in:deepseek-chat,deepseek-coder',
            'temperature' => 'numeric|between:0,2',
            'max_tokens' => 'integer|min:1|max:4096',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation errors',
                'errors' => $validator->errors()
            ], 422);
        }

        // Rate limiting disabled for DeepSeek API

        try {

            // Prepare request data with stream enabled
            $requestData = $this->prepareRequestData($request, true);

            // Set headers for streaming
            $headers = [
                'Authorization' => 'Bearer ' . config('services.deepseek.api_key'),
                'Content-Type' => 'application/json',
                'Accept' => 'text/event-stream',
                'Cache-Control' => 'no-cache',
            ];

            // Make streaming request
            $response = Http::withHeaders($headers)
                ->timeout(60)
                ->withOptions([
                    'stream' => true,
                    'verify' => false
                ])
                ->post(self::DEEPSEEK_API_URL, $requestData);

            if (!$response->successful()) {
                return response()->json([
                    'success' => false,
                    'message' => 'DeepSeek API error',
                    'error' => $response->body()
                ], $response->status());
            }

            // Return streaming response
            return response()->stream(function () use ($response) {
                $body = $response->getBody();
                while (!$body->eof()) {
                    $chunk = $body->read(1024);
                    echo $chunk;
                    flush();
                }
            }, 200, [
                'Content-Type' => 'text/event-stream',
                'Cache-Control' => 'no-cache',
                'Connection' => 'keep-alive',
                'X-Accel-Buffering' => 'no', // Disable nginx buffering
            ]);

        } catch (\Exception $e) {
            Log::error('DeepSeek Stream Error', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'client_ip' => $request->ip()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Internal server error',
                'error' => 'An error occurred while processing your request'
            ], 500);
        }
    }

    /**
     * Prepare request data for DeepSeek API
     */
    private function prepareRequestData(Request $request, bool $stream = false): array
    {
        $data = [
            'model' => $request->input('model', 'deepseek-chat'),
            'messages' => $request->input('messages'),
            'temperature' => $request->input('temperature', 0.7),
            'max_tokens' => $request->input('max_tokens', 1000),
        ];

        if ($stream) {
            $data['stream'] = true;
        }

        return $data;
    }

    /**
     * Make async HTTP request to DeepSeek API
     */
    private function makeAsyncRequest(array $data)
    {
        $apiKey = config('services.deepseek.api_key');
        
        if (!$apiKey) {
            throw new \Exception('DeepSeek API key not configured');
        }

        return Http::withHeaders([
            'Authorization' => 'Bearer ' . $apiKey,
            'Content-Type' => 'application/json',
            'Accept' => 'application/json',
        ])
        ->timeout(30)
        ->withOptions(['verify' => false])
        ->post(self::DEEPSEEK_API_URL, $data);
    }

    /**
     * Get available models
     */
    public function models(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => [
                'models' => [
                    [
                        'id' => 'deepseek-chat',
                        'name' => 'DeepSeek Chat',
                        'description' => 'General purpose chat model'
                    ],
                    [
                        'id' => 'deepseek-coder',
                        'name' => 'DeepSeek Coder',
                        'description' => 'Code generation and analysis model'
                    ]
                ]
            ]
        ]);
    }

    /**
     * Health check for DeepSeek service
     */
    public function health(): JsonResponse
    {
        try {
            $apiKey = config('services.deepseek.api_key');
            
            if (!$apiKey) {
                return response()->json([
                    'success' => false,
                    'message' => 'DeepSeek API key not configured'
                ], 500);
            }

            // Simple health check - try to make a minimal request
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $apiKey,
                'Content-Type' => 'application/json',
            ])
            ->timeout(10)
            ->post(self::DEEPSEEK_API_URL, [
                'model' => 'deepseek-chat',
                'messages' => [['role' => 'user', 'content' => 'Hello']],
                'max_tokens' => 1
            ]);

            return response()->json([
                'success' => $response->successful(),
                'status' => $response->status(),
                'message' => $response->successful() ? 'DeepSeek API is healthy' : 'DeepSeek API is not responding'
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'DeepSeek API health check failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
