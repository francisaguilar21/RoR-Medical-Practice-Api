require "test_helper"

class CompaniesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @treatment = Treatment.create!(
      code: "TEST",
      name: "Test Treatment",
      price: BigDecimal("100.00"),
      duration_minutes: 30
    )
  end

  test "should return empty array when no companies" do
    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal [], json["companies"]
  end

  test "should return company with zero balance when no appointments" do
    Company.create!(name: "acme corp")

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 1, json["companies"].length
    assert_equal "acme corp", json["companies"][0]["name"]
    assert_equal 0.0, json["companies"][0]["outstanding_balance"]
  end

  test "should return company with outstanding balance" do
    company = Company.create!(name: "acme corp")
    patient = Patient.create!(name: "John Doe", company: company)
    Appointment.create!(patient: patient, treatment: @treatment)

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 100.0, json["companies"][0]["outstanding_balance"]
  end

  test "should return company with zero balance after full payment" do
    company = Company.create!(name: "acme corp")
    patient = Patient.create!(name: "John Doe", company: company)
    Appointment.create!(patient: patient, treatment: @treatment)
    Payment.create!(patient: patient, amount: BigDecimal("100.00"))

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 0.0, json["companies"][0]["outstanding_balance"]
  end

  test "should return negative balance when overpaid" do
    company = Company.create!(name: "acme corp")
    patient = Patient.create!(name: "John Doe", company: company)
    Appointment.create!(patient: patient, treatment: @treatment)
    Payment.create!(patient: patient, amount: BigDecimal("150.00"))

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal(-50.0, json["companies"][0]["outstanding_balance"])
  end

  test "should return multiple companies with their balances" do
    company1 = Company.create!(name: "acme corp")
    company2 = Company.create!(name: "tech co")

    patient1 = Patient.create!(name: "Alice", company: company1)
    patient2 = Patient.create!(name: "Bob", company: company2)

    Appointment.create!(patient: patient1, treatment: @treatment)
    Appointment.create!(patient: patient2, treatment: @treatment)

    Payment.create!(patient: patient1, amount: BigDecimal("50.00"))

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 2, json["companies"].length

    acme = json["companies"].find { |c| c["name"] == "acme corp" }
    tech = json["companies"].find { |c| c["name"] == "tech co" }

    assert_equal 50.0, acme["outstanding_balance"]
    assert_equal 100.0, tech["outstanding_balance"]
  end

  test "should aggregate across multiple patients in same company" do
    company = Company.create!(name: "acme corp")
    patient1 = Patient.create!(name: "Alice", company: company)
    patient2 = Patient.create!(name: "Bob", company: company)

    Appointment.create!(patient: patient1, treatment: @treatment)
    Appointment.create!(patient: patient2, treatment: @treatment)

    Payment.create!(patient: patient1, amount: BigDecimal("75.00"))

    get companies_balances_url, as: :json

    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 125.0, json["companies"][0]["outstanding_balance"]
  end
end
