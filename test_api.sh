#!/bin/bash
# Manual API testing script

BASE_URL="http://localhost:3000"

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
echo "$PATIENT_RESPONSE" | jq .
PATIENT_ID=$(echo "$PATIENT_RESPONSE" | jq -r '.id')
echo ""

# Test 2: Create appointment without modifiers
echo "2. Creating appointment without modifiers..."
APPT1_RESPONSE=$(curl -s -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"99213\"
    }
  }")
echo "$APPT1_RESPONSE" | jq .
echo ""

# Test 3: Create appointment with modifiers
echo "3. Creating appointment with modifiers..."
APPT2_RESPONSE=$(curl -s -X POST "$BASE_URL/appointments" \
  -H "Content-Type: application/json" \
  -d "{
    \"appointment\": {
      \"patient_id\": $PATIENT_ID,
      \"treatment_code\": \"99214\",
      \"modifier_codes\": [\"URGENT\", \"EXECUTIVE\"]
    }
  }")
echo "$APPT2_RESPONSE" | jq .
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
echo "$PAYMENT_RESPONSE" | jq .
echo ""

# Test 5: Get company balances
echo "5. Getting company balances..."
BALANCES_RESPONSE=$(curl -s "$BASE_URL/companies/balances")
echo "$BALANCES_RESPONSE" | jq .
echo ""

echo "========================================="
echo "Testing Complete!"
echo "========================================="
