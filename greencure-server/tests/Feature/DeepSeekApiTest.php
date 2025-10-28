<?php

use Illuminate\Support\Facades\Http;

beforeEach(function () {
    // Mock the DeepSeek API key for testing
    config(['services.deepseek.api_key' => 'test-api-key']);
});

test('it can get available models', function () {
    $response = $this->getJson('/api/v1/deepseek/models');

    $response->assertStatus(200)
            ->assertJson([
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
});

test('it validates chat request parameters', function () {
    $response = $this->postJson('/api/v1/deepseek/chat', []);

    $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Validation errors'
            ]);
});

test('it handles chat request successfully', function () {
    // Mock the DeepSeek API response
    Http::fake([
        'api.deepseek.com/*' => Http::response([
            'id' => 'chatcmpl-123',
            'object' => 'chat.completion',
            'created' => 1677652288,
            'model' => 'deepseek-chat',
            'choices' => [
                [
                    'index' => 0,
                    'message' => [
                        'role' => 'assistant',
                        'content' => 'Hello! How can I help you today?'
                    ],
                    'finish_reason' => 'stop'
                ]
            ],
            'usage' => [
                'prompt_tokens' => 10,
                'completion_tokens' => 20,
                'total_tokens' => 30
            ]
        ], 200)
    ]);

    $requestData = [
        'messages' => [
            ['role' => 'user', 'content' => 'Hello']
        ],
        'model' => 'deepseek-chat',
        'temperature' => 0.7,
        'max_tokens' => 100
    ];

    $response = $this->postJson('/api/v1/deepseek/chat', $requestData);

    $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => 'chatcmpl-123',
                    'object' => 'chat.completion',
                    'model' => 'deepseek-chat'
                ]
            ]);
});

test('it handles multiple requests without rate limiting', function () {
    // Mock the DeepSeek API response
    Http::fake([
        'api.deepseek.com/*' => Http::response([
            'id' => 'chatcmpl-123',
            'object' => 'chat.completion',
            'created' => 1677652288,
            'model' => 'deepseek-chat',
            'choices' => [
                [
                    'index' => 0,
                    'message' => [
                        'role' => 'assistant',
                        'content' => 'Hello! How can I help you today?'
                    ],
                    'finish_reason' => 'stop'
                ]
            ],
            'usage' => [
                'prompt_tokens' => 10,
                'completion_tokens' => 20,
                'total_tokens' => 30
            ]
        ], 200)
    ]);

    $requestData = [
        'messages' => [
            ['role' => 'user', 'content' => 'Hello']
        ]
    ];

    // Make multiple requests to verify no rate limiting
    $response1 = $this->postJson('/api/v1/deepseek/chat', $requestData);
    $response2 = $this->postJson('/api/v1/deepseek/chat', $requestData);
    $response3 = $this->postJson('/api/v1/deepseek/chat', $requestData);

    $response1->assertStatus(200);
    $response2->assertStatus(200);
    $response3->assertStatus(200);
});

test('it handles deepseek api errors', function () {
    // Mock API error response
    Http::fake([
        'api.deepseek.com/*' => Http::response([
            'error' => [
                'message' => 'Invalid API key',
                'type' => 'invalid_request_error'
            ]
        ], 401)
    ]);

    $requestData = [
        'messages' => [
            ['role' => 'user', 'content' => 'Hello']
        ]
    ];

    $response = $this->postJson('/api/v1/deepseek/chat', $requestData);

    $response->assertStatus(401)
            ->assertJson([
                'success' => false,
                'message' => 'DeepSeek API error'
            ]);
});

test('it validates stream chat request', function () {
    $response = $this->postJson('/api/v1/deepseek/stream', []);

    $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Validation errors'
            ]);
});

test('it checks health status', function () {
    // Mock successful health check
    Http::fake([
        'api.deepseek.com/*' => Http::response([
            'id' => 'chatcmpl-health',
            'object' => 'chat.completion',
            'created' => 1677652288,
            'model' => 'deepseek-chat',
            'choices' => [
                [
                    'index' => 0,
                    'message' => [
                        'role' => 'assistant',
                        'content' => 'OK'
                    ],
                    'finish_reason' => 'stop'
                ]
            ]
        ], 200)
    ]);

    $response = $this->getJson('/api/v1/deepseek/health');

    $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'DeepSeek API is healthy'
            ]);
});
