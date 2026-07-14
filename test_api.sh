#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
API_URL="${1:-http://localhost:8000}"
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Katonic Test API - Test Suite${NC}"
echo -e "${BLUE}Target: ${API_URL}${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Function to print test header
print_test() {
    echo -e "${YELLOW}[TEST] $1${NC}"
}

# Function to print result
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ Success${NC}\n"
    else
        echo -e "${RED}✗ Failed${NC}\n"
    fi
}

# Test 1: Root endpoint
print_test "1. Root Endpoint"
curl -s -X GET "$API_URL/" | python3 -m json.tool
print_result $?

# Test 2: Health check
print_test "2. Health Check"
curl -s -X GET "$API_URL/health" | python3 -m json.tool
print_result $?

# Test 3: List items (default)
print_test "3. List Items (Default Parameters)"
curl -s -X GET "$API_URL/items" | python3 -m json.tool
print_result $?

# Test 4: List items with pagination
print_test "4. List Items (Skip=1, Limit=2)"
curl -s -X GET "$API_URL/items?skip=1&limit=2" | python3 -m json.tool
print_result $?

# Test 5: Get specific item
print_test "5. Get Specific Item (ID=2)"
curl -s -X GET "$API_URL/items/2" | python3 -m json.tool
print_result $?

# Test 6: Get non-existent item
print_test "6. Get Non-Existent Item (ID=999)"
curl -s -X GET "$API_URL/items/999" | python3 -m json.tool
print_result $?

# Test 7: Process text - uppercase only
print_test "7. Process Text - Uppercase Only"
curl -s -X POST "$API_URL/process?text=hello&uppercase=true" | python3 -m json.tool
print_result $?

# Test 8: Process text - reverse only
print_test "8. Process Text - Reverse Only"
curl -s -X POST "$API_URL/process?text=hello&reverse=true" | python3 -m json.tool
print_result $?

# Test 9: Process text - both uppercase and reverse
print_test "9. Process Text - Uppercase + Reverse"
curl -s -X POST "$API_URL/process?text=katonic&uppercase=true&reverse=true" | python3 -m json.tool
print_result $?

# Test 10: Process text - with repeat
print_test "10. Process Text - With Repeat (3 times)"
curl -s -X POST "$API_URL/process?text=api&repeat=3" | python3 -m json.tool
print_result $?

# Test 11: Process text - all parameters
print_test "11. Process Text - All Parameters Combined"
curl -s -X POST "$API_URL/process?text=test&uppercase=true&reverse=true&repeat=2" | python3 -m json.tool
print_result $?

# Test 12: Create item
print_test "12. Create New Item"
curl -s -X POST "$API_URL/items" \
  -H "Content-Type: application/json" \
  -d '{
    "id": 4,
    "name": "Monitor",
    "description": "4K UltraWide Monitor",
    "price": 599.99,
    "quantity": 3
  }' | python3 -m json.tool
print_result $?

# Test 13: Create duplicate item (should fail)
print_test "13. Create Duplicate Item (Should Fail)"
curl -s -X POST "$API_URL/items" \
  -H "Content-Type: application/json" \
  -d '{
    "id": 4,
    "name": "Monitor",
    "description": "4K UltraWide Monitor",
    "price": 599.99,
    "quantity": 3
  }' | python3 -m json.tool
print_result $?

# Test 14: Config endpoint (only if debug is enabled)
print_test "14. Configuration (Debug Mode)"
curl -s -X GET "$API_URL/config" | python3 -m json.tool
if [ $? -ne 0 ]; then
    echo -e "${YELLOW}Note: Config endpoint only available in debug mode${NC}\n"
fi

# Test 15: Empty text processing (should fail)
print_test "15. Process Empty Text (Should Fail)"
curl -s -X POST "$API_URL/process?text=" | python3 -m json.tool
print_result $?

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Test Suite Complete!${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "\n${YELLOW}Usage Examples:${NC}"
echo "  ./test_api.sh                                    # Test localhost:8000"
echo "  ./test_api.sh http://your-deployment.app         # Test remote URL"
