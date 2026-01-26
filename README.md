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

## API Documentation

For detailed API endpoint documentation including request/response examples and error handling, see:

**[API Endpoints Documentation](docs/API_Endpoints.md)**

### Quick Reference

- `POST /patients` - Create a patient with company
- `POST /appointments` - Create an appointment with optional modifiers
- `POST /payments` - Record a payment
- `GET /companies/balances` - Get all company outstanding balances

---

## Design Decisions

### Monetary Values
All monetary fields (prices, amounts, balances) use **BigDecimal** with `precision: 10, scale: 2` to ensure accurate financial calculations without floating-point errors.

### Case-Insensitive Lookups
- **Company names** are normalized to lowercase and stored with a unique index for case-insensitive matching
- **Treatment and modifier codes** are normalized to uppercase for consistent lookup

### Automatic Price Calculation
Appointment total prices are automatically calculated using:
- `before_validation :set_total_price, on: :create` - sets initial price
- `after_add/after_remove` callbacks on modifiers - recalculates when modifiers change

This ensures prices are always accurate and prevents manual override errors.

### Database Normalization
- Companies are stored separately to avoid duplication
- Treatments and modifiers are seeded from `data/treatment_data.json`
- Many-to-many relationship between appointments and modifiers uses a join table

### Transaction Safety
Patient creation wraps company lookup/creation in a database transaction to prevent orphan companies if patient validation fails.

### Query Optimization
Company balances endpoint pre-aggregates appointment and payment totals in 2 SQL queries instead of querying per company (N+1 prevention).

---

## Database Schema

### Tables

- **companies**: `id`, `name` (unique, lowercase), `created_at`, `updated_at`
- **patients**: `id`, `name`, `email`, `phone`, `company_id`, `created_at`, `updated_at`
- **treatments**: `id`, `code` (unique, uppercase), `name`, `price`, `duration_minutes`, `created_at`, `updated_at`
- **modifiers**: `id`, `code` (unique, uppercase), `name`, `description`, `price_adjustment`, `created_at`, `updated_at`
- **appointments**: `id`, `patient_id`, `treatment_id`, `total_price`, `created_at`, `updated_at`
- **appointment_modifiers**: `id`, `appointment_id`, `modifier_id` (composite unique index), `created_at`, `updated_at`
- **payments**: `id`, `patient_id`, `amount`, `created_at`, `updated_at`

### Relationships

```
Company (1) ──< (N) Patient (1) ──< (N) Appointment (N) >──< (N) Modifier
                      │                       │
                      └──< (N) Payment        └──> (1) Treatment
```

### What I want to improve:

1. Swagger to allow client applications to consume the APIs a lot easier.
2. Consider having a payment history since in a real world scenario, there would be a lot of transactions and it would be great to have a history.
3. Implementing an audit log to track data changes & transactions.
4. Implement logging for better tracking & be able to see if there are slow API processing.