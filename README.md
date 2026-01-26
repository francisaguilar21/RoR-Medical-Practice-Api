# Medical Practice API

A Ruby on Rails API application for managing medical practice appointments, payments, and company billing.

## Ruby Version

* Ruby 3.3.6
* Rails 8.0.4

## System Dependencies

* SQLite3
* Bundler
* jq (optional, for formatted JSON output in manual testing)

## Setup

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Create and initialize the database:
   ```bash
   bin/rails db:create
   bin/rails db:migrate
   bin/rails db:seed
   ```

## Running the Test Suite

Run all tests (models + controllers):
```bash
bin/rails test
```

Run specific test files:
```bash
bin/rails test test/models/appointment_test.rb
bin/rails test test/controllers/patients_controller_test.rb
```

## Running the Application

Start the Rails server:
```bash
bin/rails server
```

The API will be available at `http://localhost:3000`

## Manual API Testing

A test script is provided to manually test all API endpoints:

```bash
./test_api.sh
```

**Note:** The Rails server must be running on port 3000 before executing the test script.

The script will:
1. Create a patient with company "Acme Corporation"
2. Create an appointment without modifiers
3. Create an appointment with URGENT and EXECUTIVE modifiers
4. Record a $100 payment
5. Display the company's outstanding balance

## API Endpoints

### Create Patient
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

### Create Appointment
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

Note: `modifier_codes` is optional and can be omitted.

### Record Payment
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

### Get Company Balances
```bash
GET /companies/balances
```

Returns all companies with their outstanding balances (total appointments - total payments).
