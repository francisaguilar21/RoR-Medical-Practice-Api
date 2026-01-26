## Medical Practice API - Implementation Plan

Based on the guidelines, here's a structured approach divided into phases:

---

### **Phase 1: Database Schema & Models** ⚙️
**Goal:** Set up the data layer with proper models, migrations, and associations

**Tasks:**
1. Create migrations for:
   - `companies` (name, timestamps)
   - `patients` (name, email, phone, company reference)
   - `treatments` (code, name, price as decimal, duration_minutes)
   - `modifiers` (code, name, description, price_adjustment as decimal)
   - `appointments` (patient reference, treatment reference, total_price as decimal, timestamps)
   - `appointment_modifiers` (join table: appointment reference, modifier reference)
   - `payments` (patient reference, amount as decimal, timestamps)

2. Create Active Record models with:
   - Associations (has_many, belongs_to, has_many through)
   - Basic validations (presence, uniqueness where needed, numericality for prices)
   - Use BigDecimal for all monetary fields (precision: 10, scale: 2)

3. Create seed file to import treatment_data.json

**Deliverables:**
- 7 migration files
- 7 model files with associations and basic validations
- Working `db:seed` that imports treatment data

---

### **Phase 2: Business Logic & Calculations** 💼
**Goal:** Implement core business logic for price calculation and balance tracking

**Tasks:**
1. Add method to `Appointment` model:
   - `calculate_total_price` - sums treatment price + all modifier adjustments
   
2. Add method to `Company` model:
   - `outstanding_balance` - calculates total appointments cost minus total payments for all patients

3. Add callbacks:
   - `Appointment` before_create: auto-calculate and set `total_price`

4. Unit tests for:
   - Price calculations with various modifier combinations
   - Company balance calculations
   - Edge cases (no modifiers, multiple modifiers, no payments)

**Deliverables:**
- Business logic methods tested and working
- Test coverage for calculations

---

### **Phase 3: API Endpoints - Part 1 (Create Operations)** 🔌
**Goal:** Implement POST endpoints for creating resources

**Tasks:**
1. Create controllers:
   - `PatientsController` with `create` action
   - `AppointmentsController` with `create` action
   - `PaymentsController` with `create` action

2. Implement logic:
   - Patient creation: find_or_create company by name
   - Appointment creation: validate treatment/modifiers exist, create with associations
   - Payment creation: record against patient

3. Return appropriate HTTP status codes:
   - 201 Created for success
   - 422 Unprocessable Entity for validation errors
   - 404 Not Found for missing resources

4. Add routes to routes.rb

5. Integration tests for each endpoint

**Deliverables:**
- 3 controllers with create actions
- JSON responses with appropriate status codes
- Integration tests

---

### **Phase 4: API Endpoints - Part 2 (Read Operations)** 📊
**Goal:** Implement GET endpoint for company balances

**Tasks:**
1. Create `CompaniesController` with `index` action:
   - Returns all companies with their outstanding balances
   - Format: `[{ name: "Company A", balance: "250.00" }, ...]`

2. Consider performance:
   - Eager load associations to avoid N+1 queries
   - Use SQL aggregations where beneficial

3. Add route to routes.rb

4. Integration tests

**Deliverables:**
- Companies controller with balance reporting
- Optimized queries
- Tests

---

### **Phase 5: Documentation** 📝
**Goal:** Create comprehensive documentation for setup, usage, and API endpoints

**Tasks:**
1. Update README.md with:
   - Project overview and purpose
   - Setup instructions (dependencies, database setup)
   - How to run the test suite
   - How to run the application
   - Manual API testing instructions

2. Document all API endpoints with:
   - Request format (method, path, headers)
   - Request body examples
   - Response body examples
   - Status codes and error responses
   - Example curl commands

3. Document design decisions:
   - BigDecimal for monetary values
   - Case-insensitive company lookup
   - Automatic price calculation
   - Database normalization choices

4. Add inline code comments where needed:
   - Complex business logic
   - Non-obvious decisions
   - Performance optimizations

**Deliverables:**
- Comprehensive README with all API documentation
- Clear setup and usage instructions
- Request/response examples for all endpoints
- Design decision documentation

---

### **Phase 6: Refactoring & Architecture Refinement** 🛡️

**Goals:** 
- Slim down controllers using Service Objects and Concerns, improve code organization
- Add robust error handling and polish the API

**Tasks:**
1. Create Service Objects for complex business logic:
   - `PatientCreator` - encapsulate patient + company creation with transaction
   - `AppointmentCreator` - handle appointment + modifiers association
   - `PaymentRecorder` - encapsulate payment creation logic
   - Each service returns success/failure result objects

2. Create Shared ServiceResult class:
   - Extracted from duplicate Result classes in each service
   - `ServiceResult` with error_type field for structured error handling
   - Located in app/services/service_result.rb
   - Provides .not_found? and .validation_error? helper methods

3. Create API Responses Concern:
   - `ApiResponses` concern for standardized JSON responses
   - Shared methods: `render_error`, `render_success`, `render_not_found`
   - DRY up error handling across controllers

4. Refactor Controllers to use Service Objects:
   - Move validation logic to services
   - Controllers become thin coordinators
   - Use structured error_type instead of fragile string matching
   - Handle result objects and render appropriate responses

5. Update tests:
   - Add unit tests for service objects
   - Controller tests verified to work with new structure
   - All tests passing (75 tests, 202 assertions)

6. Add proper error responses:
   - Standardized JSON error format across all endpoints
   - Consistent validation error messages
   - Handle edge cases (invalid IDs, missing data)
   - Whitespace validation for all text inputs

**Deliverables:**
- 3 service objects (app/services/)
- 1 shared ServiceResult class (app/services/service_result.rb)
- 1 concern for API responses (app/controllers/concerns/)
- Refactored controllers (thin and focused)
- Updated test suite with service object tests (75 total tests)
- Consistent error handling across all endpoints
- Whitespace input validation

---

### **Phase 7: Final Testing** ✅
**Goal:** Ensure everything works end-to-end and prepare for deployment

**Tasks:**
1. Run full test suite and verify all tests pass:
   - Model tests (unit tests for business logic)
   - Controller tests (integration tests for API)
   - Fix any failing tests

2. Test the complete workflow manually:
   - Reset database (db:drop, db:create, db:migrate)
   - Seed treatment data (db:seed)
   - Run test_api.sh script
   - Verify all endpoints work correctly
   - Check error handling for edge cases

3. Performance validation:
   - Verify no N+1 queries in company balances
   - Check response times for large datasets
   - Test concurrent requests if applicable

4. Code quality check:
   - Run RuboCop and fix any issues
   - Review code for consistency
   - Ensure proper error messages

5. Final review:
   - Verify all requirements from Guidelines.md are met
   - Check git history is clean
   - Prepare for code review

**Deliverables:**
- All tests passing (52+ tests, 126+ assertions)
- Manual testing completed successfully
- Code quality verified
- Application ready for review/deployment

---

## Key Technical Decisions:

1. **BigDecimal Storage:** All price/amount fields will use `decimal` type with `precision: 10, scale: 2`
2. **Validations:** Start moderate - presence, basic format, positive numbers for amounts
3. **JSON Responses:** Simple, clear structure - no complex serializers initially
4. **Testing:** Focus on integration tests for API + unit tests for calculations
5. **Company Lookup:** Case-insensitive name matching when finding/creating companies

---