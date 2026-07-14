# Katonic AppStudio Deployment Guide

Complete step-by-step guide for deploying the Katonic Test API to Katonic AppStudio with different parameter configurations.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [GitHub Setup](#github-setup)
3. [Katonic Configuration](#katonic-configuration)
4. [Deployment Steps](#deployment-steps)
5. [Testing Procedures](#testing-procedures)
6. [Parameter Configurations](#parameter-configurations)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

- GitHub account (for repository hosting)
- Katonic Platform access (AppStudio module)
- Git installed locally
- curl or Postman for testing
- Docker (optional, for local testing)

---

## GitHub Setup

### Step 1: Create GitHub Repository

1. Go to [GitHub](https://github.com/new)
2. Create a new repository:
   - **Repository name:** `katonic-test-api`
   - **Description:** Katonic AppStudio Test API
   - **Visibility:** Public
   - **Add .gitignore:** Python
   - Click **Create repository**

### Step 2: Clone and Push Project Files

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/katonic-test-api.git
cd katonic-test-api

# Copy all project files to this directory
# (api_app.py, requirements.txt, Dockerfile, .env.example, etc.)

# Initialize git and push
git config user.email "your@email.com"
git config user.name "Your Name"

git add .
git commit -m "Initial commit: Katonic Test API"
git branch -M main
git push -u origin main
```

### Step 3: Verify Repository

Visit `https://github.com/YOUR_USERNAME/katonic-test-api` to verify all files are uploaded:
- ✓ api_app.py
- ✓ requirements.txt
- ✓ Dockerfile
- ✓ .env.example
- ✓ docker-compose.yml
- ✓ README.md
- ✓ test_api.sh / test_api.bat

---

## Katonic Configuration

### Step 1: Access AppStudio

1. Log in to Katonic Platform
2. Navigate to **AppStudio** (usually in left sidebar)
3. Click **Create New Application** or **Add Application**

### Step 2: Configure Source Repository

In the application setup screen:

```
Application Name: Katonic Test API
Source Type: Git Repository
Repository URL: https://github.com/YOUR_USERNAME/katonic-test-api.git
Branch: main
```

### Step 3: Configure Build Settings

```
Build Type: Docker
Dockerfile Path: ./Dockerfile
Build Context: ./
```

### Step 4: Configure Runtime Settings

```
Port: 8000
Health Check: /health
Health Check Interval: 30 seconds
```

---

## Deployment Steps

### Method 1: Simple Deployment (Single Configuration)

**Step 1: Basic Environment Variables**

```
API_NAME=Katonic Production API
API_VERSION=1.0.0
ENVIRONMENT=production
DEBUG_MODE=false
MAX_ITEMS=100
TIMEOUT=30
PORT=8000
```

**Step 2: Deploy**

1. In Katonic AppStudio, click **Deploy**
2. Wait for build completion (typically 2-5 minutes)
3. Verify deployment status shows "Running"

**Step 3: Test Deployment**

```bash
# Get the deployment URL from Katonic dashboard
DEPLOYMENT_URL="https://your-app.katonic.platform"

# Test health endpoint
curl $DEPLOYMENT_URL/health

# Response should show:
# {
#   "status": "healthy",
#   "api_name": "Katonic Production API",
#   "environment": "production",
#   "version": "1.0.0"
# }
```

---

### Method 2: Multi-Environment Deployment

Deploy the same code with different parameter sets.

#### Environment 1: Development

**Create new deployment variant:**

1. In AppStudio, select your application
2. Click **Create New Variant** or **Add Environment**
3. Set name: `api-dev`
4. Configure environment variables:

```
API_NAME=Katonic Dev API
ENVIRONMENT=development
DEBUG_MODE=true
MAX_ITEMS=50
TIMEOUT=30
```

5. Deploy

#### Environment 2: Staging

1. Create another variant: `api-staging`
2. Configure environment variables:

```
API_NAME=Katonic Staging API
ENVIRONMENT=staging
DEBUG_MODE=false
MAX_ITEMS=100
TIMEOUT=45
```

3. Deploy

#### Environment 3: Production

1. Create final variant: `api-prod`
2. Configure environment variables:

```
API_NAME=Katonic Production API
ENVIRONMENT=production
DEBUG_MODE=false
MAX_ITEMS=200
TIMEOUT=60
```

3. Deploy

---

## Testing Procedures

### Test 1: Basic Connectivity

```bash
# Test with curl
curl https://your-deployment.katonic.platform/health

# Expected response:
# {"status": "healthy", ...}
```

### Test 2: Health Check with Parameters

```bash
# Development environment
curl https://dev.your-deployment.katonic.platform/health

# Should show:
# "environment": "development"

# Production environment
curl https://prod.your-deployment.katonic.platform/health

# Should show:
# "environment": "production"
```

### Test 3: Items Endpoint - Pagination

```bash
# List first 5 items
curl "https://your-deployment.katonic.platform/items?skip=0&limit=5"

# List items 2-4
curl "https://your-deployment.katonic.platform/items?skip=1&limit=3"

# Test with MAX_ITEMS limit
curl "https://your-deployment.katonic.platform/items?skip=0&limit=250"
# Should be limited by MAX_ITEMS env variable
```

### Test 4: Process Endpoint - Different Parameters

**Test Case 4a: Uppercase Processing**
```bash
curl "https://your-deployment.katonic.platform/process?text=hello&uppercase=true&repeat=1"

# Expected output:
# {
#   "input": "hello",
#   "processed": "HELLO",
#   "parameters": { "uppercase": true, "repeat": 1, ... }
# }
```

**Test Case 4b: Text Reversal**
```bash
curl "https://your-deployment.katonic.platform/process?text=hello&reverse=true&repeat=1"

# Expected output:
# {
#   "input": "hello",
#   "processed": "olleh",
#   ...
# }
```

**Test Case 4c: Combined Parameters**
```bash
curl "https://your-deployment.katonic.platform/process?text=katonic&uppercase=true&reverse=true&repeat=2"

# Expected output:
# {
#   "input": "katonic",
#   "processed": "CINOTАК CINOTАК",
#   ...
# }
```

**Test Case 4d: Repeat Parameter**
```bash
curl "https://your-deployment.katonic.platform/process?text=api&repeat=5"

# Expected output:
# {
#   "input": "api",
#   "processed": "api api api api api",
#   "parameters": { "repeat": 5, ... }
# }
```

### Test 5: Configuration Endpoint (Debug Mode Only)

For development/staging deployments with DEBUG_MODE=true:

```bash
curl https://dev.your-deployment.katonic.platform/config

# Expected response:
# {
#   "api_name": "Katonic Dev API",
#   "environment": "development",
#   "debug_mode": true,
#   "max_items": 50,
#   "timeout": 30
# }
```

For production with DEBUG_MODE=false:

```bash
curl https://prod.your-deployment.katonic.platform/config

# Expected response:
# {
#   "detail": "Debug mode not enabled"
# }
```

### Test 6: Create Item Endpoint

```bash
curl -X POST "https://your-deployment.katonic.platform/items" \
  -H "Content-Type: application/json" \
  -d '{
    "id": 10,
    "name": "Test Item",
    "description": "Created via API",
    "price": 49.99,
    "quantity": 5
  }'

# Expected response:
# {
#   "id": 10,
#   "name": "Test Item",
#   "description": "Created via API",
#   "price": 49.99,
#   "quantity": 5
# }
```

---

## Parameter Configurations

### Configuration Set 1: Development

**Use Case:** Local development and testing

```
API_NAME=Katonic Development API
API_VERSION=1.0.0
ENVIRONMENT=development
DEBUG_MODE=true
MAX_ITEMS=50
TIMEOUT=30
PORT=8000
```

**Testing Focus:**
- Configuration visibility (debug endpoint accessible)
- Smaller dataset for faster testing
- Development-friendly settings

### Configuration Set 2: Staging

**Use Case:** Pre-production testing

```
API_NAME=Katonic Staging API
API_VERSION=1.0.0
ENVIRONMENT=staging
DEBUG_MODE=false
MAX_ITEMS=100
TIMEOUT=45
PORT=8000
```

**Testing Focus:**
- Realistic parameters without debug info
- Medium dataset size
- Extended timeout for testing

### Configuration Set 3: Production

**Use Case:** Live deployment

```
API_NAME=Katonic Production API
API_VERSION=1.0.0
ENVIRONMENT=production
DEBUG_MODE=false
MAX_ITEMS=200
TIMEOUT=60
PORT=8000
```

**Testing Focus:**
- Full security (debug disabled)
- Large dataset support
- Extended timeout for stability

### Configuration Set 4: Custom Testing

**Use Case:** Specific parameter combinations

```
# Ultra-lite (minimal resources)
API_NAME=Katonic Lite
ENVIRONMENT=testing
DEBUG_MODE=true
MAX_ITEMS=10
TIMEOUT=10
PORT=8000

# Heavy-load (stress testing)
API_NAME=Katonic Heavy
ENVIRONMENT=testing
DEBUG_MODE=false
MAX_ITEMS=500
TIMEOUT=120
PORT=8000
```

---

## Testing Procedures Summary Table

| Test | Endpoint | Method | Parameters | Expected Result |
|------|----------|--------|-----------|-----------------|
| Health | `/health` | GET | - | 200 with status |
| List Items | `/items` | GET | skip=0, limit=10 | 200 with items array |
| Pagination | `/items` | GET | skip=1, limit=5 | 200 with 5 items |
| Get Item | `/items/2` | GET | - | 200 with single item |
| 404 Error | `/items/999` | GET | - | 404 not found |
| Uppercase | `/process` | POST | text=hello, uppercase=true | 200 with "HELLO" |
| Reverse | `/process` | POST | text=hello, reverse=true | 200 with "olleh" |
| Combined | `/process` | POST | text=api, uppercase=true, reverse=true | 200 with "IPA" |
| Repeat | `/process` | POST | text=api, repeat=3 | 200 with "api api api" |
| Create | `/items` | POST | JSON body | 201 with created item |
| Config | `/config` | GET | - | 200 (dev) or 403 (prod) |

---

## Troubleshooting

### Issue 1: Deployment Fails to Build

**Problem:** Docker build fails during deployment

**Solutions:**
1. Verify all files are in repository (especially requirements.txt)
2. Check Dockerfile syntax
3. View build logs in Katonic AppStudio
4. Test locally: `docker build -t test .`

### Issue 2: Endpoints Return 404

**Problem:** API endpoints not found

**Solutions:**
1. Verify deployment completed successfully
2. Check the correct URL in Katonic dashboard
3. Verify health endpoint works: `/health`
4. Check application logs

### Issue 3: Environment Variables Not Applied

**Problem:** Environment variables don't show updated values

**Solutions:**
1. Update variables in Katonic AppStudio
2. **Redeploy** the application (variables don't update on running instances)
3. Verify in `/config` endpoint (debug mode only)
4. Check application logs for configuration loading

### Issue 4: Debug Endpoint Returns 403

**Problem:** `/config` endpoint forbidden

**Solutions:**
1. This is **expected** for production deployments
2. Only available when `DEBUG_MODE=true`
3. Use development/staging variants to test this

### Issue 5: Rate Limits or Timeouts

**Problem:** Requests timing out or being rate limited

**Solutions:**
1. Increase `TIMEOUT` environment variable
2. Reduce `MAX_ITEMS` if loading large datasets
3. Check Katonic platform limits
4. Review application logs for bottlenecks

### Issue 6: Container Crashes on Startup

**Problem:** Application container exits immediately

**Solutions:**
1. Check logs: `docker logs <container_id>`
2. Verify PORT environment variable matches Katonic config
3. Test locally: `python api_app.py`
4. Check for missing dependencies in requirements.txt

---

## Quick Reference Commands

```bash
# Test development variant
curl https://dev.your-app.katonic.platform/health

# Test staging variant  
curl https://staging.your-app.katonic.platform/health

# Test production variant
curl https://prod.your-app.katonic.platform/health

# Full API test
./test_api.sh https://your-app.katonic.platform

# Create item
curl -X POST "https://your-app.katonic.platform/items" \
  -H "Content-Type: application/json" \
  -d '{"id":1,"name":"Item","price":99.99,"quantity":1}'

# Complex process request
curl "https://your-app.katonic.platform/process?text=Katonic&uppercase=true&reverse=true&repeat=2"
```

---

## Summary

You now have a complete test setup for Katonic AppStudio with:

✓ Simple REST API with multiple endpoints  
✓ Environment variable configuration  
✓ Docker containerization  
✓ GitHub repository  
✓ Multiple parameter configurations  
✓ Automated testing scripts  
✓ Complete deployment documentation  

Start with development environment, test thoroughly, then move to production!
