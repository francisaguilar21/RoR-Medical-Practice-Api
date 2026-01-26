#!/bin/bash
# Manual API testing script

BASE_URL="http://localhost:3000"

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
PATIENT_RESPONSE=$(curl -s -X POST "$BASE_URL/patients" \
  -H "Content-Type: application/json" \
  -d '{
    "patient": {
      "name": "John Doe",
      "email": "john@example.com",
      "phone": "555-1234",
      "company_name": "Acme Corporation"
    }
  }')
echo "$PATIENT_RESPONSE" | $JSON_FORMATTER
if command -v jq &> /dev/null; then
  PATIENT_ID=$(echo "$PATIENT_RESPONSE" | jq -r '.id')
else
  PATIENT_ID=$(echo "$PATIENT_RESPONSE" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
fi
echo ""

# Test 2: Create appointment without modifiers
echo "2. Creating appointment without modifiers..."
APPT1_RESPONSE=$(curl -s -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"PEM\"
    }
  }")
echo "$APPT1_RESPONSE" | $JSON_FORMATTER
echo ""

# Test 3: Create appointment with modifiers
echo "3. Creating appointment with modifiers..."
APPT2_RESPONSE=$(curl -s -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"CONSULT\",
      \"modifier_codes\": [\"URGENT\", \"EXECUTIVE\"]
    }
  }")
echo "$APPT2_RESPONSE" | $JSON_FORMATTER
echo ""

# Test 4: Record payment
echo "4. Recording payment..."
PAYMENT_RESPONSE=$(curl -s -X POST "$BASE_URL/payments" \
  -H "Content-Type: application/json" \
  -d "{
    \"payment\": {
      \"patient_id\": $PATIENT_ID,
      \"amount\": \"100.00\"
    }
  }")
echo "$PAYMENT_RESPONSE" | $JSON_FORMATTER
echo ""

# Test 5: Get company balances
echo "5. Getting company balances..."
BALANCES_RESPONSE=$(curl -s "$BASE_URL/companies/balances")
echo "$BALANCES_RESPONSE" | $JSON_FORMATTER
echo ""

echo "========================================="
echo "Testing Complete!"
echo "========================================="
