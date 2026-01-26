# API Endpoints

## Create Patient

Creates a new patient and automatically finds or creates the associated company.

**Request:**
```bash
POST /patients
Content-Type: application/json

{
  "patient": {
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "555-1234",
    "company_name": "Acme Corporation"
  }
}
```

**Success Response (201 Created):**
```json
{
  "id": 1,
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "555-1234",
  "company": {
    "id": 1,
    "name": "acme corporation"
  }
}
```

**Error Responses:**

- **422 Unprocessable Entity** - Validation errors
```json
{
  "errors": ["Name can't be blank"]
}
```

- **422 Unprocessable Entity** - Missing company name
```json
{
  "errors": ["Company name can't be blank"]
}
```

**Notes:**
- Company names are normalized to lowercase for case-insensitive matching
- If a company with the same name exists, the patient will be associated with it
- Email format is validated

---

## Create Appointment

Creates an appointment for a patient with a treatment and optional modifiers. The total price is automatically calculated based on the treatment price and modifier adjustments.

**Request:**
```bash
POST /appointments
Content-Type: application/json

{
  "appointment": {
    "patient_id": 1,
    "treatment_code": "PEM",
    "modifier_codes": ["URGENT", "EXECUTIVE"]
  }
}
```

**Success Response (201 Created):**
```json
{
  "id": 1,
  "patient_id": 1,
  "treatment": {
    "code": "PEM",
    "name": "Preventive Medicine Evaluation",
    "price": "150.0"
  },
  "modifiers": [
    {
      "code": "URGENT",
      "name": "Urgent Care",
      "price_adjustment": "50.0"
    },
    {
      "code": "EXECUTIVE",
      "name": "Executive Service",
      "price_adjustment": "100.0"
    }
  ],
  "total_price": "300.0",
  "created_at": "2026-01-26T14:30:00.000Z"
}
```

**Error Responses:**

- **404 Not Found** - Patient doesn't exist
```json
{
  "errors": ["Couldn't find Patient with 'id'=999"]
}
```

- **404 Not Found** - Treatment code doesn't exist
```json
{
  "errors": ["Couldn't find Treatment"]
}
```

- **422 Unprocessable Entity** - Invalid modifier codes
```json
{
  "errors": ["One or more modifier codes not found: INVALID"]
}
```

- **422 Unprocessable Entity** - Missing treatment code
```json
{
  "errors": ["Treatment code can't be blank"]
}
```

**Notes:**
- `modifier_codes` is optional and can be omitted
- Treatment and modifier codes are case-insensitive
- Duplicate modifier codes are automatically deduplicated
- Total price is calculated as: treatment price + sum of all modifier adjustments

---

## Record Payment

Records a payment for a patient's account.

**Request:**
```bash
POST /payments
Content-Type: application/json

{
  "payment": {
    "patient_id": 1,
    "amount": "100.00"
  }
}
```

**Success Response (201 Created):**
```json
{
  "id": 1,
  "patient_id": 1,
  "amount": "100.0",
  "created_at": "2026-01-26T14:35:00.000Z"
}
```

**Error Responses:**

- **404 Not Found** - Patient doesn't exist
```json
{
  "errors": ["Couldn't find Patient with 'id'=999"]
}
```

- **422 Unprocessable Entity** - Invalid amount
```json
{
  "errors": ["Amount must be greater than 0"]
}
```

**Notes:**
- Amount must be a positive number
- Payments are tracked per patient, not per appointment

---

## Get Company Balances

Returns all companies with their outstanding balances. The balance is calculated as total appointment costs minus total payments for all patients in the company.

**Request:**
```bash
GET /companies/balances
```

**Success Response (200 OK):**
```json
{
  "companies": [
    {
      "name": "acme corporation",
      "outstanding_balance": 200.0
    },
    {
      "name": "tech solutions inc",
      "outstanding_balance": 0.0
    }
  ]
}
```

**Notes:**
- Outstanding balance = sum of all appointment total_price - sum of all payments
- Negative balances indicate overpayment
- Query is optimized to avoid N+1 queries using SQL aggregations
