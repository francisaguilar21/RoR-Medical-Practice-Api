require "test_helper"

class CompanyTest < ActiveSupport::TestCase
  def setup
    @company = Company.create!(name: "Test Corp")
    @treatment = Treatment.create!(
      code: "TEST",
      name: "Test Treatment",
      price: BigDecimal("100.00"),
      duration_minutes: 30
    )
  end

  test "outstanding_balance is zero with no appointments or payments" do
    assert_equal BigDecimal("0"), @company.outstanding_balance
  end

  test "outstanding_balance equals appointment total with no payments" do
    patient = Patient.create!(name: "John Doe", company: @company)
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )

    assert_equal BigDecimal("150.00"), @company.outstanding_balance
  end

  test "outstanding_balance is zero when payments match appointments" do
    patient = Patient.create!(name: "John Doe", company: @company)
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )
    Payment.create!(patient: patient, amount: BigDecimal("150.00"))

    assert_equal BigDecimal("0"), @company.outstanding_balance
  end

  test "outstanding_balance shows remaining balance after partial payment" do
    patient = Patient.create!(name: "John Doe", company: @company)
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )
    Payment.create!(patient: patient, amount: BigDecimal("75.00"))

    assert_equal BigDecimal("75.00"), @company.outstanding_balance
  end

  test "outstanding_balance is negative when overpaid" do
    patient = Patient.create!(name: "John Doe", company: @company)
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )
    Payment.create!(patient: patient, amount: BigDecimal("200.00"))

    assert_equal BigDecimal("-50.00"), @company.outstanding_balance
  end

  test "outstanding_balance aggregates across multiple patients" do
    patient1 = Patient.create!(name: "John Doe", company: @company)
    patient2 = Patient.create!(name: "Jane Smith", company: @company)

    Appointment.create!(
      patient: patient1,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )
    Appointment.create!(
      patient: patient2,
      treatment: @treatment,
      total_price: BigDecimal("200.00")
    )

    Payment.create!(patient: patient1, amount: BigDecimal("100.00"))
    Payment.create!(patient: patient2, amount: BigDecimal("50.00"))

    # Total appointments: 350, Total payments: 150, Balance: 200
    assert_equal BigDecimal("200.00"), @company.outstanding_balance
  end

  test "outstanding_balance handles multiple appointments per patient" do
    patient = Patient.create!(name: "John Doe", company: @company)

    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("100.00")
    )
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("150.00")
    )
    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("75.00")
    )

    Payment.create!(patient: patient, amount: BigDecimal("200.00"))

    # Total appointments: 325, Total payments: 200, Balance: 125
    assert_equal BigDecimal("125.00"), @company.outstanding_balance
  end

  test "outstanding_balance handles multiple payments per patient" do
    patient = Patient.create!(name: "John Doe", company: @company)

    Appointment.create!(
      patient: patient,
      treatment: @treatment,
      total_price: BigDecimal("500.00")
    )

    Payment.create!(patient: patient, amount: BigDecimal("100.00"))
    Payment.create!(patient: patient, amount: BigDecimal("150.00"))
    Payment.create!(patient: patient, amount: BigDecimal("200.00"))

    # Total appointments: 500, Total payments: 450, Balance: 50
    assert_equal BigDecimal("50.00"), @company.outstanding_balance
  end

  test "company name is required" do
    company = Company.new
    assert_not company.valid?
    assert_includes company.errors[:name], "can't be blank"
  end

  test "company name is normalized to lowercase" do
    company = Company.create!(name: "  ACME Corp  ")
    assert_equal "acme corp", company.name
  end

  test "company name must be unique (case-insensitive)" do
    Company.create!(name: "Acme Corp")
    duplicate = Company.new(name: "ACME CORP")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "company name strips whitespace" do
    company = Company.create!(name: "  Whitespace Test Corp  ")
    assert_equal "whitespace test corp", company.name
  end
end
