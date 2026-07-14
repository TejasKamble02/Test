# Katonic Test API

A simple FastAPI REST API project designed for testing Katonic AppStudio deployment with configurable environment variables.

## 📋 Features

- **FastAPI REST API** - Modern, fast, production-ready API framework
- **Environment Variable Configuration** - All settings configurable via environment variables
- **Multiple Endpoints** - Health checks, item management, text processing
- **Docker Support** - Ready for containerized deployment
- **Interactive Documentation** - Auto-generated API docs via Swagger UI

## 📁 Project Structure

```
.
├── api_app.py              # Main FastAPI application
├── requirements.txt        # Python dependencies
├── Dockerfile              # Docker configuration
├── .env.example            # Example environment variables
├── .gitignore              # Git ignore file
└── README.md               # This file
```

## 🚀 Quick Start

### Local Development

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/katonic-test-api.git
   cd katonic-test-api
   ```

2. **Create virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your desired values
   ```

5. **Run the application**
   ```bash
   python api_app.py
   ```

   The API will be available at `http://localhost:8000`

6. **View API documentation**
   - Swagger UI: `http://localhost:8000/docs`
   - ReDoc: `http://localhost:8000/redoc`

## 📦 Docker Deployment

### Build Docker Image

```bash
docker build -t katonic-test-api:latest .
```

### Run Container

```bash
docker run -p 8000:8000 \
  -e API_NAME="My Custom API" \
  -e ENVIRONMENT="production" \
  -e DEBUG_MODE="false" \
  -e MAX_ITEMS="50" \
  katonic-test-api:latest
```

### Run with .env file

```bash
docker run -p 8000:8000 \
  --env-file .env \
  katonic-test-api:latest
```

## 🔧 Environment Variables

Configure the API using the following environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `API_NAME` | Katonic Test API | Name of the API |
| `API_VERSION` | 1.0.0 | API version |
| `ENVIRONMENT` | development | Environment (development/staging/production) |
| `DEBUG_MODE` | false | Enable debug mode (reveals configuration) |
| `MAX_ITEMS` | 100 | Maximum items per request |
| `TIMEOUT` | 30 | Request timeout in seconds |
| `PORT` | 8000 | Port to run the server on |

## 📡 API Endpoints

### Health Check
```
GET /health
```
Returns the current health status and configuration info.

**Response:**
```json
{
  "status": "healthy",
  "api_name": "Katonic Test API",
  "environment": "production",
  "version": "1.0.0"
}
```

### List Items
```
GET /items?skip=0&limit=10
```
List items with pagination support.

**Query Parameters:**
- `skip` (int, default=0): Number of items to skip
- `limit` (int, default=10, max=MAX_ITEMS): Number of items to return

### Get Item
```
GET /items/{item_id}
```
Get a specific item by ID.

### Create Item
```
POST /items
```
Create a new item.

**Request Body:**
```json
{
  "id": 4,
  "name": "New Item",
  "description": "Item description",
  "price": 99.99,
  "quantity": 10
}
```

### Process Text
```
POST /process?text=hello&uppercase=true&reverse=false&repeat=1
```
Process text with configurable parameters.

**Query Parameters:**
- `text` (string, required): Input text to process
- `uppercase` (boolean, default=false): Convert to uppercase
- `reverse` (boolean, default=false): Reverse the text
- `repeat` (integer, default=1, max=5): Number of times to repeat

**Response:**
```json
{
  "input": "hello",
  "processed": "HELLO",
  "parameters": {
    "uppercase": true,
    "reverse": false,
    "repeat": 1,
    "api_version": "1.0.0",
    "environment": "production",
    "debug_mode": false
  }
}
```

### Get Configuration (Debug Only)
```
GET /config
```
Returns current configuration (only available when DEBUG_MODE=true).

## 🧪 Testing Different Parameters

### Test 1: Development Environment
```bash
docker run -p 8000:8000 \
  -e API_NAME="Dev API" \
  -e ENVIRONMENT="development" \
  -e DEBUG_MODE="true" \
  -e MAX_ITEMS="50" \
  katonic-test-api:latest
```

Then access:
- Health: `curl http://localhost:8000/health`
- Config: `curl http://localhost:8000/config`

### Test 2: Production Environment
```bash
docker run -p 8000:8000 \
  -e API_NAME="Production API" \
  -e ENVIRONMENT="production" \
  -e DEBUG_MODE="false" \
  -e MAX_ITEMS="1000" \
  -e TIMEOUT="60" \
  -e PORT="8000" \
  katonic-test-api:latest
```

### Test 3: Process Endpoint with Different Parameters
```bash
# Test 1: Uppercase only
curl "http://localhost:8000/process?text=hello&uppercase=true"

# Test 2: Reverse only
curl "http://localhost:8000/process?text=hello&reverse=true"

# Test 3: Both uppercase and reverse
curl "http://localhost:8000/process?text=hello&uppercase=true&reverse=true&repeat=2"

# Test 4: Longer text
curl "http://localhost:8000/process?text=Katonic%20Test%20API&uppercase=false&reverse=true&repeat=1"
```

## 🔄 Testing with Katonic AppStudio

### Step 1: Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/yourusername/katonic-test-api.git
git push -u origin main
```

### Step 2: Configure in Katonic

1. Go to **AppStudio** in Katonic Platform
2. Create a new application
3. Select **Git Repository** as source
4. Enter repository URL: `https://github.com/yourusername/katonic-test-api.git`
5. Add environment variables:
   ```
   API_NAME=Katonic Production API
   ENVIRONMENT=production
   DEBUG_MODE=false
   MAX_ITEMS=100
   ```
6. Deploy

### Step 3: Test Deployment

After deployment, test the different endpoints:

```bash
# Replace DEPLOYMENT_URL with your actual Katonic deployment URL
DEPLOYMENT_URL="https://your-katonic-deployment.app"

# Test 1: Health check
curl $DEPLOYMENT_URL/health

# Test 2: List items
curl "$DEPLOYMENT_URL/items?skip=0&limit=5"

# Test 3: Process endpoint with parameters
curl "$DEPLOYMENT_URL/process?text=KatonicTest&uppercase=true&reverse=false&repeat=1"
```

### Step 4: Test with Different Parameters

In Katonic AppStudio, update environment variables and redeploy:

**Test Set 1 - Debug Mode**
```
DEBUG_MODE=true
MAX_ITEMS=50
ENVIRONMENT=staging
```

**Test Set 2 - Production**
```
DEBUG_MODE=false
MAX_ITEMS=200
ENVIRONMENT=production
TIMEOUT=60
```

## 📊 Sample API Responses

### GET /items
```json
[
  {
    "id": 1,
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 999.99,
    "quantity": 5
  },
  {
    "id": 2,
    "name": "Mouse",
    "description": "Wireless mouse",
    "price": 29.99,
    "quantity": 50
  }
]
```

### POST /process
```json
{
  "input": "katonic",
  "processed": "CINOTАК CINOTАК",
  "parameters": {
    "uppercase": true,
    "reverse": true,
    "repeat": 2,
    "api_version": "1.0.0",
    "environment": "production",
    "debug_mode": false
  }
}
```

## 🐛 Troubleshooting

### Port already in use
```bash
# On Linux/Mac
lsof -i :8000
kill -9 <PID>

# On Windows
netstat -ano | findstr :8000
taskkill /PID <PID> /F
```

### Connection refused
- Ensure the application is running: `python api_app.py`
- Check the port is correct: `http://localhost:8000`
- Verify environment variables are set correctly

### Docker issues
```bash
# Rebuild image without cache
docker build --no-cache -t katonic-test-api:latest .

# View logs
docker logs <container_id>

# Debug shell
docker run -it --entrypoint /bin/bash katonic-test-api:latest
```

## 📝 Notes

- The API uses in-memory data storage (data is lost when container stops)
- For production use, add a database (PostgreSQL, MongoDB, etc.)
- Expand endpoints and add authentication as needed
- Monitor logs in Katonic AppStudio for debugging

## 📄 License

MIT License - feel free to use for testing and development.

## 🤝 Support

For Katonic AppStudio specific questions, refer to the Katonic documentation.
