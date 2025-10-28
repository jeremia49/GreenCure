# DeepSeek API Proxy Documentation

This document describes the DeepSeek AI Chat API proxy endpoints that have been implemented in the GreenCure server.

## Overview

The DeepSeek API proxy provides fast, async communication with the DeepSeek AI service, including support for both regular chat completions and streaming responses.

## Configuration

Add the following environment variables to your `.env` file:

```env
DEEPSEEK_API_KEY=your_deepseek_api_key_here
DEEPSEEK_API_URL=https://api.deepseek.com/v1
DEEPSEEK_TIMEOUT=30
DEEPSEEK_RATE_LIMIT=60
```

## API Endpoints

### Base URL
All endpoints are prefixed with `/api/v1/deepseek/`

### 1. Chat Completion
**POST** `/api/v1/deepseek/chat`

Send a chat request to DeepSeek AI and get a complete response.

#### Request Body
```json
{
  "messages": [
    {
      "role": "user",
      "content": "Hello, how are you?"
    }
  ],
  "model": "deepseek-chat",
  "temperature": 0.7,
  "max_tokens": 1000,
  "stream": false
}
```

#### Parameters
- `messages` (required): Array of message objects
  - `role`: "system", "user", or "assistant"
  - `content`: The message content
- `model` (optional): "deepseek-chat" or "deepseek-coder" (default: "deepseek-chat")
- `temperature` (optional): Number between 0-2 (default: 0.7)
- `max_tokens` (optional): Integer 1-4096 (default: 1000)
- `stream` (optional): Boolean (default: false)

#### Response
```json
{
  "success": true,
  "data": {
    "id": "chatcmpl-123",
    "object": "chat.completion",
    "created": 1677652288,
    "model": "deepseek-chat",
    "choices": [
      {
        "index": 0,
        "message": {
          "role": "assistant",
          "content": "Hello! I'm doing well, thank you for asking."
        },
        "finish_reason": "stop"
      }
    ],
    "usage": {
      "prompt_tokens": 10,
      "completion_tokens": 20,
      "total_tokens": 30
    }
  },
  "usage": {
    "prompt_tokens": 10,
    "completion_tokens": 20,
    "total_tokens": 30
  },
  "model": "deepseek-chat"
}
```

### 2. Streaming Chat
**POST** `/api/v1/deepseek/stream`

Send a chat request and receive a streaming response for real-time chat.

#### Request Body
Same as regular chat, but streaming is automatically enabled.

#### Response
Returns a Server-Sent Events (SSE) stream with the following format:
```
data: {"id":"chatcmpl-123","object":"chat.completion.chunk","created":1677652288,"model":"deepseek-chat","choices":[{"index":0,"delta":{"role":"assistant","content":"Hello"},"finish_reason":null}]}

data: {"id":"chatcmpl-123","object":"chat.completion.chunk","created":1677652288,"model":"deepseek-chat","choices":[{"index":0,"delta":{"content":"!"},"finish_reason":null}]}

data: [DONE]
```

### 3. Available Models
**GET** `/api/v1/deepseek/models`

Get a list of available DeepSeek models.

#### Response
```json
{
  "success": true,
  "data": {
    "models": [
      {
        "id": "deepseek-chat",
        "name": "DeepSeek Chat",
        "description": "General purpose chat model"
      },
      {
        "id": "deepseek-coder",
        "name": "DeepSeek Coder",
        "description": "Code generation and analysis model"
      }
    ]
  }
}
```

### 4. Health Check
**GET** `/api/v1/deepseek/health`

Check if the DeepSeek API is accessible and working.

#### Response
```json
{
  "success": true,
  "status": 200,
  "message": "DeepSeek API is healthy"
}
```

## Rate Limiting

The API implements rate limiting to prevent abuse:
- **Rate Limit**: 60 requests per minute per IP address
- **Cache TTL**: 5 minutes
- **Response**: 429 status code when rate limit exceeded

## Error Handling

### Common Error Responses

#### Validation Error (422)
```json
{
  "success": false,
  "message": "Validation errors",
  "errors": {
    "messages": ["The messages field is required."]
  }
}
```

#### Rate Limit Exceeded (429)
```json
{
  "success": false,
  "message": "Rate limit exceeded. Please try again later.",
  "retry_after": 300
}
```

#### API Error (varies)
```json
{
  "success": false,
  "message": "DeepSeek API error",
  "error": {
    "message": "Invalid API key",
    "type": "invalid_request_error"
  }
}
```

#### Internal Server Error (500)
```json
{
  "success": false,
  "message": "Internal server error",
  "error": "An error occurred while processing your request"
}
```

## Usage Examples

### JavaScript/Fetch
```javascript
// Regular chat
const response = await fetch('/api/v1/deepseek/chat', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    messages: [
      { role: 'user', content: 'Hello, how are you?' }
    ],
    model: 'deepseek-chat',
    temperature: 0.7,
    max_tokens: 1000
  })
});

const data = await response.json();
console.log(data.data.choices[0].message.content);
```

### Streaming Chat
```javascript
// Streaming chat
const response = await fetch('/api/v1/deepseek/stream', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    messages: [
      { role: 'user', content: 'Tell me a story' }
    ],
    model: 'deepseek-chat'
  })
});

const reader = response.body.getReader();
const decoder = new TextDecoder();

while (true) {
  const { done, value } = await reader.read();
  if (done) break;
  
  const chunk = decoder.decode(value);
  const lines = chunk.split('\n');
  
  for (const line of lines) {
    if (line.startsWith('data: ')) {
      const data = line.slice(6);
      if (data === '[DONE]') break;
      
      try {
        const parsed = JSON.parse(data);
        console.log(parsed.choices[0].delta.content);
      } catch (e) {
        // Handle parsing errors
      }
    }
  }
}
```

### cURL Examples
```bash
# Regular chat
curl -X POST http://localhost:8000/api/v1/deepseek/chat \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "user", "content": "Hello, how are you?"}
    ],
    "model": "deepseek-chat",
    "temperature": 0.7,
    "max_tokens": 1000
  }'

# Health check
curl -X GET http://localhost:8000/api/v1/deepseek/health

# Get models
curl -X GET http://localhost:8000/api/v1/deepseek/models
```

## Performance Features

1. **Async Processing**: All requests are processed asynchronously for maximum speed
2. **Connection Pooling**: HTTP connections are reused for better performance
3. **Streaming Support**: Real-time responses for better user experience
4. **Rate Limiting**: Prevents API abuse and ensures fair usage
5. **Caching**: Intelligent caching for improved response times
6. **Error Handling**: Comprehensive error handling with detailed messages

## Security Features

1. **API Key Protection**: DeepSeek API key is stored securely in environment variables
2. **Rate Limiting**: Prevents abuse and ensures service availability
3. **Input Validation**: All inputs are validated before processing
4. **Error Logging**: Detailed logging for debugging and monitoring
5. **IP-based Limiting**: Rate limiting is applied per IP address

## Testing

Run the test suite to verify functionality:

```bash
php artisan test tests/Feature/DeepSeekApiTest.php
```

## Monitoring

The API includes comprehensive logging for:
- Request/response details
- Error tracking
- Performance metrics
- Rate limiting events

Check the Laravel logs for detailed information about API usage and errors.
