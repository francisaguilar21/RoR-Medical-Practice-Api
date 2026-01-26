#!/bin/bash
# Manual API testing script

BASE_URL="http://localhost:3000"

# Track test results
TESTS_PASSED=0
TESTS_FAILED=0
FAILED_TESTS=()

# Check if jq is available, fallback to cat
if command -v jq &> /dev/null; then
  JSON_FORMATTER="jq ."
else
  JSON_FORMATTER="cat"
  echo "Note: jq not installed, using plain JSON output"
  echo ""
fi

echo "========================================="
echo "Testing Medical Practice API"
echo "========================================="
echo ""

# Test 1: Create a patient
echo "1. Creating patient..."
PATIENT_HTTP_CODE=$(curl -s -w "%{http_code}" -o /tmp/patient_response.json -X POST "$BASE_URL/patients" \
  -H "Content-Type: application/json" \
  -d '{
    "patient": {
      "name": "John Doe",
      "email": "john@example.com",
      "phone": "555-1234",
      "company_name": "Acme Corporation"
    }
  }')

PATIENT_RESPONSE=$(cat /tmp/patient_response.json)
echo "$PATIENT_RESPONSE" | $JSON_FORMATTER

if [ "$PATIENT_HTTP_CODE" == "201" ]; then
  echo "✓ Patient created successfully (HTTP $PATIENT_HTTP_CODE)"
  TESTS_PASSED=$((TESTS_PASSED + 1))
  if command -v jq &> /dev/null; then
    PATIENT_ID=$(echo "$PATIENT_RESPONSE" | jq -r '.id')
  else
    PATIENT_ID=$(echo "$PATIENT_RESPONSE" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
  fi
else
  echo "✗ Failed to create patient (HTTP $PATIENT_HTTP_CODE)"
  TESTS_FAILED=$((TESTS_FAILED + 1))
  FAILED_TESTS+=("Create patient")
  echo "Aborting remaining tests..."
  echo ""
  echo "========================================="
  echo "Tests: $TESTS_PASSED passed, $TESTS_FAILED failed"
  echo "Failed: ${FAILED_TESTS[@]}"
  echo "========================================="
  exit 1
fi
echo ""

# Test 2: Create appointment without modifiers
echo "2. Creating appointment without modifiers..."
APPT1_HTTP_CODE=$(curl -s -w "%{http_code}" -o /tmp/appt1_response.json -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"PEM\"
    }
  }")

APPT1_RESPONSE=$(cat /tmp/appt1_response.json)
echo "$APPT1_RESPONSE" | $JSON_FORMATTER

if [ "$APPT1_HTTP_CODE" == "201" ]; then
  echo "✓ Appointment created successfully (HTTP $APPT1_HTTP_CODE)"
  TESTS_PASSED=$((TESTS_PASSED + 1))
else
  echo "✗ Failed to create appointment (HTTP $APPT1_HTTP_CODE)"
  TESTS_FAILED=$((TESTS_FAILED + 1))
  FAILED_TESTS+=("Create appointment without modifiers")
fi
echo ""

# Test 3: Create appointment with modifiers
echo "3. Creating appointment with modifiers..."
APPT2_HTTP_CODE=$(curl -s -w "%{http_code}" -o /tmp/appt2_response.json -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"CONSULT\",
      \"modifier_codes\": [\"URGENT\", \"EXECUTIVE\"]
    }
  }")

APPT2_RESPONSE=$(cat /tmp/appt2_response.json)
echo "$APPT2_RESPONSE" | $JSON_FORMATTER

if [ "$APPT2_HTTP_CODE" == "201" ]; then
  echo "✓ Appointment with modifiers created successfully (HTTP $APPT2_HTTP_CODE)"
  TESTS_PASSED=$((TESTS_PASSED + 1))
else
  echo "✗ Failed to create appointment with modifiers (HTTP $APPT2_HTTP_CODE)"
  TESTS_FAILED=$((TESTS_FAILED + 1))
  FAILED_TESTS+=("Create appointment with modifiers")
fi
echo ""

# Test 4: Record payment
echo "4. Recording payment..."
PAYMENT_HTTP_CODE=$(curl -s -w "%{http_code}" -o /tmp/payment_response.json -X POST "$BASE_URL/payments" \
  -H "Content-Type: application/json" \
  -d "{
    \"payment\": {
      \"patient_id\": $PATIENT_ID,
      \"amount\": \"100.00\"
    }
  }")

PAYMENT_RESPONSE=$(cat /tmp/payment_response.json)
echo "$PAYMENT_RESPONSE" | $JSON_FORMATTER

if [ "$PAYMENT_HTTP_CODE" == "201" ]; then
  echo "✓ Payment recorded successfully (HTTP $PAYMENT_HTTP_CODE)"
  TESTS_PASSED=$((TESTS_PASSED + 1))
else
  echo "✗ Failed to record payment (HTTP $PAYMENT_HTTP_CODE)"
  TESTS_FAILED=$((TESTS_FAILED + 1))
  FAILED_TESTS+=("Record payment")
fi
echo ""

# Test 5: Get company balances
echo "5. Getting company balances..."
BALANCES_HTTP_CODE=$(curl -s -w "%{http_code}" -o /tmp/balances_response.json "$BASE_URL/companies/balances")

BALANCES_RESPONSE=$(cat /tmp/balances_response.json)
echo "$BALANCES_RESPONSE" | $JSON_FORMATTER

if [ "$BALANCES_HTTP_CODE" == "200" ]; then
  echo "✓ Company balances retrieved successfully (HTTP $BALANCES_HTTP_CODE)"
  TESTS_PASSED=$((TESTS_PASSED + 1))
else
  echo "✗ Failed to get company balances (HTTP $BALANCES_HTTP_CODE)"
  TESTS_FAILED=$((TESTS_FAILED + 1))
  FAILED_TESTS+=("Get company balances")
fi
echo ""

# Cleanup temp files
rm -f /tmp/patient_response.json /tmp/appt1_response.json /tmp/appt2_response.json /tmp/payment_response.json /tmp/balances_response.json

echo "========================================="
echo "Testing Complete!"
echo "========================================="
echo "Results: $TESTS_PASSED passed, $TESTS_FAILED failed"

if [ $TESTS_FAILED -gt 0 ]; then
  echo "Failed tests:"
  for test in "${FAILED_TESTS[@]}"; do
    echo "  - $test"
  done
  exit 1
else
  echo "All tests passed! ✓"
  exit 0
fi
