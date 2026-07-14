@echo off
setlocal enabledelayedexpansion

REM Configuration
set API_URL=%1
if "%API_URL%"=="" set API_URL=http://localhost:8000

echo.
echo ========================================
echo Katonic Test API - Test Suite
echo Target: %API_URL%
echo ========================================
echo.

REM Test 1: Root endpoint
echo [TEST] 1. Root Endpoint
curl -s -X GET "%API_URL%/"
echo.
echo.

REM Test 2: Health check
echo [TEST] 2. Health Check
curl -s -X GET "%API_URL%/health"
echo.
echo.

REM Test 3: List items
echo [TEST] 3. List Items (Default)
curl -s -X GET "%API_URL%/items"
echo.
echo.

REM Test 4: List items with pagination
echo [TEST] 4. List Items (Skip=1, Limit=2)
curl -s -X GET "%API_URL%/items?skip=1^&limit=2"
echo.
echo.

REM Test 5: Get specific item
echo [TEST] 5. Get Specific Item (ID=2)
curl -s -X GET "%API_URL%/items/2"
echo.
echo.

REM Test 6: Process text - uppercase
echo [TEST] 6. Process Text - Uppercase
curl -s -X POST "%API_URL%/process?text=hello^&uppercase=true"
echo.
echo.

REM Test 7: Process text - reverse
echo [TEST] 7. Process Text - Reverse
curl -s -X POST "%API_URL%/process?text=hello^&reverse=true"
echo.
echo.

REM Test 8: Process text - combined
echo [TEST] 8. Process Text - Uppercase + Reverse
curl -s -X POST "%API_URL%/process?text=katonic^&uppercase=true^&reverse=true"
echo.
echo.

REM Test 9: Process text - with repeat
echo [TEST] 9. Process Text - With Repeat
curl -s -X POST "%API_URL%/process?text=api^&repeat=3"
echo.
echo.

REM Test 10: Create item
echo [TEST] 10. Create New Item
curl -s -X POST "%API_URL%/items" ^
  -H "Content-Type: application/json" ^
  -d "{\"id\": 4, \"name\": \"Monitor\", \"description\": \"4K Monitor\", \"price\": 599.99, \"quantity\": 3}"
echo.
echo.

REM Test 11: Config endpoint
echo [TEST] 11. Configuration (Debug Mode)
curl -s -X GET "%API_URL%/config"
echo.
echo.

echo ========================================
echo Test Suite Complete!
echo ========================================
echo.
echo Usage: test_api.bat [URL]
echo Example: test_api.bat http://your-deployment.app
