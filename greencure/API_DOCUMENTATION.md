# GreenCure Server API Documentation

## Base URL
```
```

## Authentication
The API uses Laravel Sanctum for authentication. Include the Bearer token in the Authorization header:
```
Authorization: Bearer {your_token}
```

## Response Format
All API responses follow this consistent format:
```json
{
    "success": true|false,
    "message": "Optional message",
    "data": {}, // Response data
    "errors": {} // Validation errors (when success: false)
}
```

---

## 🔐 Authentication Endpoints

### 1. Register User
**POST** `/api/v1/register`

Register a new user account.

**Request Body:**
```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "password_confirmation": "password123"
}
```

**Response (201):**
```json
{
    "success": true,
    "message": "User registered successfully",
    "data": {
        "user": {
            "id": 1,
            "name": "John Doe",
            "email": "john@example.com",
            "is_admin": false,
            "email_verified_at": null,
            "created_at": "2024-01-01T00:00:00.000000Z",
            "updated_at": "2024-01-01T00:00:00.000000Z"
        },
        "token": "1|abc123...",
        "token_type": "Bearer"
    }
}
```

### 2. Login User
**POST** `/api/v1/login`

Authenticate user and get access token.

**Request Body:**
```json
{
    "email": "john@example.com",
    "password": "password123"
}
```

**Response (200):**
```json
{
    "success": true,
    "message": "Login successful",
    "data": {
        "user": {
            "id": 1,
            "name": "John Doe",
            "email": "john@example.com",
            "is_admin": false
        },
        "token": "1|abc123...",
        "token_type": "Bearer"
    }
}
```

### 3. Get Current User
**GET** `/api/v1/me`

Get authenticated user information.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
    "success": true,
    "data": {
        "id": 1,
        "name": "John Doe",
        "email": "john@example.com",
        "is_admin": false,
        "email_verified_at": null,
        "created_at": "2024-01-01T00:00:00.000000Z",
        "updated_at": "2024-01-01T00:00:00.000000Z"
    }
}
```

### 4. Logout User
**POST** `/api/v1/logout`

Revoke current access token.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
    "success": true,
    "message": "Logout successful"
}
```

### 5. Forgot Password
**POST** `/api/v1/forgot-password`

Send password reset link to user's email.

**Request Body:**
```json
{
    "email": "john@example.com"
}
```

**Response (200):**
```json
{
    "success": true,
    "message": "Password reset link sent to your email"
}
```

### 6. Reset Password
**POST** `/api/v1/reset-password`

Reset user password using token from email.

**Request Body:**
```json
{
    "token": "reset_token_from_email",
    "email": "john@example.com",
    "password": "newpassword123",
    "password_confirmation": "newpassword123"
}
```

**Response (200):**
```json
{
    "success": true,
    "message": "Password reset successful"
}
```

---

## 📚 Tutorial Endpoints

### 1. Get All Tutorials
**GET** `/api/v1/tutorials`

Get paginated list of published tutorials.

**Query Parameters:**
- `difficulty` (optional): Filter by difficulty level (beginner, intermediate, advanced)
- `search` (optional): Search in title, description, and content
- `page` (optional): Page number for pagination

**Example Request:**
```
GET /api/v1/tutorials?difficulty=beginner&search=gardening&page=1
```

**Response (200):**
```json
{
    "success": true,
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": 1,
                "title": "Basic Gardening Techniques",
                "description": "Learn the fundamentals of gardening",
                "content": "Full tutorial content...",
                "image": "tutorial-image.jpg",
                "video_url": "https://youtube.com/watch?v=...",
                "duration_minutes": 30,
                "difficulty_level": "beginner",
                "tags": ["gardening", "beginner", "plants"],
                "is_published": true,
                "views_count": 150,
                "created_at": "2024-01-01T00:00:00.000000Z",
                "updated_at": "2024-01-01T00:00:00.000000Z"
            }
        ],
        "first_page_url": "http://localhost/api/v1/tutorials?page=1",
        "from": 1,
        "last_page": 5,
        "last_page_url": "http://localhost/api/v1/tutorials?page=5",
        "links": [...],
        "next_page_url": "http://localhost/api/v1/tutorials?page=2",
        "path": "http://localhost/api/v1/tutorials",
        "per_page": 10,
        "prev_page_url": null,
        "to": 10,
        "total": 50
    }
}
```

### 2. Get Single Tutorial
**GET** `/api/v1/tutorials/{id}`

Get a specific tutorial by ID.

**Response (200):**
```json
{
    "success": true,
    "data": {
        "id": 1,
        "title": "Basic Gardening Techniques",
        "description": "Learn the fundamentals of gardening",
        "content": "Full tutorial content...",
        "image": "tutorial-image.jpg",
        "video_url": "https://youtube.com/watch?v=...",
        "duration_minutes": 30,
        "difficulty_level": "beginner",
        "tags": ["gardening", "beginner", "plants"],
        "is_published": true,
        "views_count": 151,
        "created_at": "2024-01-01T00:00:00.000000Z",
        "updated_at": "2024-01-01T00:00:00.000000Z"
    }
}
```

**Response (404) - Tutorial not found or not published:**
```json
{
    "success": false,
    "message": "Tutorial not found"
}
```

---

## 🍽️ Recipe Endpoints

### 1. Get All Recipes
**GET** `/api/v1/recipes`

Get paginated list of published recipes.

**Query Parameters:**
- `difficulty` (optional): Filter by difficulty level (beginner, intermediate, advanced)
- `max_time` (optional): Filter by maximum total cooking time in minutes
- `search` (optional): Search in title, description, ingredients, and instructions
- `page` (optional): Page number for pagination

**Example Request:**
```
GET /api/v1/recipes?difficulty=beginner&max_time=30&search=vegetarian&page=1
```

**Response (200):**
```json
{
    "success": true,
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": 1,
                "title": "Green Smoothie Bowl",
                "description": "Healthy and nutritious smoothie bowl",
                "ingredients": "2 cups spinach, 1 banana, 1/2 avocado...",
                "instructions": "1. Blend all ingredients...",
                "image": "recipe-image.jpg",
                "prep_time_minutes": 10,
                "cook_time_minutes": 0,
                "servings": 2,
                "difficulty_level": "beginner",
                "tags": ["smoothie", "healthy", "vegetarian"],
                "nutrition_info": {
                    "calories": 250,
                    "protein": 8,
                    "carbs": 35,
                    "fat": 12
                },
                "is_published": true,
                "views_count": 200,
                "created_at": "2024-01-01T00:00:00.000000Z",
                "updated_at": "2024-01-01T00:00:00.000000Z"
            }
        ],
        "pagination": "..."
    }
}
```

### 2. Get Single Recipe
**GET** `/api/v1/recipes/{id}`

Get a specific recipe by ID.

**Response (200):**
```json
{
    "success": true,
    "data": {
        "id": 1,
        "title": "Green Smoothie Bowl",
        "description": "Healthy and nutritious smoothie bowl",
        "ingredients": "2 cups spinach, 1 banana, 1/2 avocado...",
        "instructions": "1. Blend all ingredients...",
        "image": "recipe-image.jpg",
        "prep_time_minutes": 10,
        "cook_time_minutes": 0,
        "servings": 2,
        "difficulty_level": "beginner",
        "tags": ["smoothie", "healthy", "vegetarian"],
        "nutrition_info": {
            "calories": 250,
            "protein": 8,
            "carbs": 35,
            "fat": 12
        },
        "is_published": true,
        "views_count": 201,
        "created_at": "2024-01-01T00:00:00.000000Z",
        "updated_at": "2024-01-01T00:00:00.000000Z"
    }
}
```

---

## 🖼️ Gallery Endpoints

### 1. Get All Gallery Items
**GET** `/api/v1/galleries`

Get paginated list of published gallery items.

**Query Parameters:**
- `category` (optional): Filter by category
- `search` (optional): Search in title, description, and category
- `page` (optional): Page number for pagination

**Example Request:**
```
GET /api/v1/galleries?category=plants&search=herbs&page=1
```

**Response (200):**
```json
{
    "success": true,
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": 1,
                "title": "Herb Garden Collection",
                "description": "Beautiful collection of herbs",
                "image": "gallery-image.jpg",
                "image_alt": "Herb garden with various plants",
                "category": "plants",
                "tags": ["herbs", "garden", "plants"],
                "is_published": true,
                "views_count": 75,
                "created_at": "2024-01-01T00:00:00.000000Z",
                "updated_at": "2024-01-01T00:00:00.000000Z"
            }
        ],
        "pagination": "..."
    }
}
```

### 2. Get Single Gallery Item
**GET** `/api/v1/galleries/{id}`

Get a specific gallery item by ID.

**Response (200):**
```json
{
    "success": true,
    "data": {
        "id": 1,
        "title": "Herb Garden Collection",
        "description": "Beautiful collection of herbs",
        "image": "gallery-image.jpg",
        "image_alt": "Herb garden with various plants",
        "category": "plants",
        "tags": ["herbs", "garden", "plants"],
        "is_published": true,
        "views_count": 76,
        "created_at": "2024-01-01T00:00:00.000000Z",
        "updated_at": "2024-01-01T00:00:00.000000Z"
    }
}
```

---

## 🤖 DeepSeek AI Chat API

### 1. Chat Completion
**POST** `/api/v1/deepseek/chat`

Send a chat request to DeepSeek AI and get a complete response.

**Request Body:**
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

**Parameters:**
- `messages` (required): Array of message objects
  - `role`: "system", "user", or "assistant"
  - `content`: The message content
- `model` (optional): "deepseek-chat" or "deepseek-coder" (default: "deepseek-chat")
- `temperature` (optional): Number between 0-2 (default: 0.7)
- `max_tokens` (optional): Integer 1-4096 (default: 1000)
- `stream` (optional): Boolean (default: false)

**Response (200):**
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

**Request Body:**
Same as regular chat, but streaming is automatically enabled.

**Response:**
Returns a Server-Sent Events (SSE) stream with the following format:
```
data: {"id":"chatcmpl-123","object":"chat.completion.chunk","created":1677652288,"model":"deepseek-chat","choices":[{"index":0,"delta":{"role":"assistant","content":"Hello"},"finish_reason":null}]}

data: {"id":"chatcmpl-123","object":"chat.completion.chunk","created":1677652288,"model":"deepseek-chat","choices":[{"index":0,"delta":{"content":"!"},"finish_reason":null}]}

data: [DONE]
```

### 3. Available Models
**GET** `/api/v1/deepseek/models`

Get a list of available DeepSeek models.

**Response (200):**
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

**Response (200):**
```json
{
    "success": true,
    "status": 200,
    "message": "DeepSeek API is healthy"
}
```

**Response (500) - API not accessible:**
```json
{
    "success": false,
    "message": "DeepSeek API health check failed",
    "error": "Connection timeout"
}
```

### DeepSeek API Error Responses

**Rate Limit Exceeded (429):**
```json
{
    "success": false,
    "message": "Rate limit exceeded. Please try again later.",
    "retry_after": 300
}
```

**API Error (varies):**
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

**Validation Error (422):**
```json
{
    "success": false,
    "message": "Validation errors",
    "errors": {
        "messages": ["The messages field is required."]
    }
}
```

### DeepSeek API Usage Examples

**JavaScript/Fetch:**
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

**Streaming Chat:**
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

**cURL Examples:**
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

### DeepSeek API Configuration

Add the following environment variables to your `.env` file:

```env
DEEPSEEK_API_KEY=your_deepseek_api_key_here
DEEPSEEK_API_URL=https://api.deepseek.com/v1
DEEPSEEK_TIMEOUT=30
DEEPSEEK_RATE_LIMIT=60
```

### DeepSeek API Features

1. **Async Processing**: All requests are processed asynchronously for maximum speed
2. **Streaming Support**: Real-time responses for better user experience
3. **Rate Limiting**: 60 requests per minute per IP address
4. **Error Handling**: Comprehensive error handling with detailed messages
5. **Input Validation**: All inputs are validated before processing
6. **Health Monitoring**: Built-in health check endpoint
7. **Model Support**: Both chat and code generation models available

---

## 🔍 Search Endpoint

### Global Search
**GET** `/api/v1/search`

Search across all content types (tutorials, recipes, galleries).

**Query Parameters:**
- `q` (required): Search query

**Example Request:**
```
GET /api/v1/search?q=gardening
```

**Response (200):**
```json
{
    "success": true,
    "data": {
        "tutorials": [
            {
                "id": 1,
                "title": "Basic Gardening Techniques",
                "description": "Learn the fundamentals of gardening",
                "difficulty_level": "beginner",
                "views_count": 150
            }
        ],
        "recipes": [
            {
                "id": 2,
                "title": "Garden Fresh Salad",
                "description": "Fresh salad from your garden",
                "difficulty_level": "beginner",
                "views_count": 100
            }
        ],
        "galleries": [
            {
                "id": 3,
                "title": "Garden Photos",
                "description": "Beautiful garden images",
                "category": "plants",
                "views_count": 50
            }
        ],
        "total_results": 3
    }
}
```

---

## 📊 Data Models

### User Model
```json
{
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "is_admin": false,
    "email_verified_at": "2024-01-01T00:00:00.000000Z",
    "created_at": "2024-01-01T00:00:00.000000Z",
    "updated_at": "2024-01-01T00:00:00.000000Z"
}
```

### Tutorial Model
```json
{
    "id": 1,
    "title": "Tutorial Title",
    "description": "Tutorial description",
    "content": "Full tutorial content",
    "image": "image.jpg",
    "video_url": "https://youtube.com/watch?v=...",
    "duration_minutes": 30,
    "difficulty_level": "beginner|intermediate|advanced",
    "tags": ["tag1", "tag2"],
    "is_published": true,
    "views_count": 100,
    "created_at": "2024-01-01T00:00:00.000000Z",
    "updated_at": "2024-01-01T00:00:00.000000Z"
}
```

### Recipe Model
```json
{
    "id": 1,
    "title": "Recipe Title",
    "description": "Recipe description",
    "ingredients": "List of ingredients",
    "instructions": "Step-by-step instructions",
    "image": "image.jpg",
    "prep_time_minutes": 15,
    "cook_time_minutes": 30,
    "servings": 4,
    "difficulty_level": "beginner|intermediate|advanced",
    "tags": ["tag1", "tag2"],
    "nutrition_info": {
        "calories": 250,
        "protein": 8,
        "carbs": 35,
        "fat": 12
    },
    "is_published": true,
    "views_count": 100,
    "created_at": "2024-01-01T00:00:00.000000Z",
    "updated_at": "2024-01-01T00:00:00.000000Z"
}
```

### Gallery Model
```json
{
    "id": 1,
    "title": "Gallery Title",
    "description": "Gallery description",
    "image": "image.jpg",
    "image_alt": "Alt text for image",
    "category": "plants|recipes|tutorials",
    "tags": ["tag1", "tag2"],
    "is_published": true,
    "views_count": 100,
    "created_at": "2024-01-01T00:00:00.000000Z",
    "updated_at": "2024-01-01T00:00:00.000000Z"
}
```

---

## 🚨 Error Responses

### Validation Error (422)
```json
{
    "success": false,
    "message": "Validation errors",
    "errors": {
        "email": ["The email field is required."],
        "password": ["The password must be at least 8 characters."]
    }
}
```

### Authentication Error (401)
```json
{
    "success": false,
    "message": "Invalid credentials"
}
```

### Not Found Error (404)
```json
{
    "success": false,
    "message": "Tutorial not found"
}
```

### Server Error (500)
```json
{
    "success": false,
    "message": "Unable to send password reset link"
}
```

---

## 🔧 Development Notes

### Authentication Flow
1. Register or login to get access token
2. Include token in Authorization header for protected routes
3. Use `/me` endpoint to verify token validity
4. Call `/logout` to revoke token

### Pagination
All list endpoints support pagination with these parameters:
- `page`: Page number (default: 1)
- `per_page`: Items per page (default: 10)

### Search Functionality
- Tutorials: Search in title, description, content
- Recipes: Search in title, description, ingredients, instructions  
- Galleries: Search in title, description, category
- Global search: Search across all content types

### Filtering
- Tutorials: Filter by `difficulty` (beginner, intermediate, advanced)
- Recipes: Filter by `difficulty` and `max_time` (total cooking time)
- Galleries: Filter by `category`

### Rate Limiting
API endpoints may have rate limiting applied. Check response headers for rate limit information.

### CORS
The API supports CORS for cross-origin requests from web applications.

---

## 📱 Mobile App Integration

### Example API Client Usage

**JavaScript/React Native:**
```javascript
const API_BASE = 'http://your-domain.com/api/v1';

// Register user
const register = async (userData) => {
    const response = await fetch(`${API_BASE}/register`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(userData)
    });
    return response.json();
};

// Login user
const login = async (credentials) => {
    const response = await fetch(`${API_BASE}/login`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(credentials)
    });
    return response.json();
};

// Get tutorials with authentication
const getTutorials = async (token, filters = {}) => {
    const params = new URLSearchParams(filters);
    const response = await fetch(`${API_BASE}/tutorials?${params}`, {
        headers: {
            'Authorization': `Bearer ${token}`,
        }
    });
    return response.json();
};

// DeepSeek AI Chat
const chatWithAI = async (messages, options = {}) => {
    const response = await fetch(`${API_BASE}/deepseek/chat`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            messages,
            model: options.model || 'deepseek-chat',
            temperature: options.temperature || 0.7,
            max_tokens: options.max_tokens || 1000,
        })
    });
    return response.json();
};

// DeepSeek Streaming Chat
const streamChatWithAI = async (messages, options = {}) => {
    const response = await fetch(`${API_BASE}/deepseek/stream`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            messages,
            model: options.model || 'deepseek-chat',
        })
    });

    const reader = response.body.getReader();
    const decoder = new TextDecoder();

    return {
        async *[Symbol.asyncIterator]() {
            while (true) {
                const { done, value } = await reader.read();
                if (done) break;
                
                const chunk = decoder.decode(value);
                const lines = chunk.split('\n');
                
                for (const line of lines) {
                    if (line.startsWith('data: ')) {
                        const data = line.slice(6);
                        if (data === '[DONE]') return;
                        
                        try {
                            const parsed = JSON.parse(data);
                            if (parsed.choices?.[0]?.delta?.content) {
                                yield parsed.choices[0].delta.content;
                            }
                        } catch (e) {
                            // Handle parsing errors
                        }
                    }
                }
            }
        }
    };
};

// Usage examples:
// Regular chat
const response = await chatWithAI([
    { role: 'user', content: 'Hello, how are you?' }
]);
console.log(response.data.choices[0].message.content);

// Streaming chat
const stream = await streamChatWithAI([
    { role: 'user', content: 'Tell me a story' }
]);
for await (const chunk of stream) {
    console.log(chunk); // Real-time response chunks
}
```

**Flutter/Dart:**
```dart
class ApiService {
  static const String baseUrl = 'http://your-domain.com/api/v1';
  
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }
  
  Future<Map<String, dynamic>> getTutorials(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tutorials'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return jsonDecode(response.body);
  }

  // DeepSeek AI Chat
  Future<Map<String, dynamic>> chatWithAI(List<Map<String, String>> messages) async {
    final response = await http.post(
      Uri.parse('$baseUrl/deepseek/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'messages': messages,
        'model': 'deepseek-chat',
        'temperature': 0.7,
        'max_tokens': 1000,
      }),
    );
    return jsonDecode(response.body);
  }

  // DeepSeek Streaming Chat
  Stream<String> streamChatWithAI(List<Map<String, String>> messages) async* {
    final request = http.Request('POST', Uri.parse('$baseUrl/deepseek/stream'));
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({
      'messages': messages,
      'model': 'deepseek-chat',
    });

    final streamedResponse = await request.send();
    final stream = streamedResponse.stream.transform(utf8.decoder);

    await for (final chunk in stream) {
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final data = line.substring(6);
          if (data == '[DONE]') break;
          
          try {
            final parsed = jsonDecode(data);
            if (parsed['choices'] != null && parsed['choices'].isNotEmpty) {
              final delta = parsed['choices'][0]['delta'];
              if (delta != null && delta['content'] != null) {
                yield delta['content'];
              }
            }
          } catch (e) {
            // Handle parsing errors
          }
        }
      }
    }
  }
}
```

This API documentation provides everything you need to integrate with the GreenCure server for your mobile app development!
