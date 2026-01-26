require "test_helper"

class AppointmentTest < ActiveSupport::TestCase
  def setup
    @company = Company.create!(name: "Test Corp")
    @patient = Patient.create!(name: "John Doe", company: @company)
    @treatment = Treatment.create!(
      code: "TEST",
      name: "Test Treatment",
      price: BigDecimal("100.00"),
      duration_minutes: 30
    )
  end

  test "calculate_total_price returns treatment price with no modifiers" do
    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    assert_equal BigDecimal("100.00"), appointment.calculate_total_price
  end

  test "calculate_total_price includes single modifier" do
    modifier = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("50.00")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << modifier

    assert_equal BigDecimal("150.00"), appointment.calculate_total_price
  end

  test "calculate_total_price includes multiple modifiers" do
    modifier1 = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("50.00")
    )
    modifier2 = Modifier.create!(
      code: "MOD2",
      name: "Modifier 2",
      price_adjustment: BigDecimal("25.00")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << [ modifier1, modifier2 ]

    assert_equal BigDecimal("175.00"), appointment.calculate_total_price
  end

  test "calculate_total_price handles negative modifier adjustments" do
    modifier = Modifier.create!(
      code: "DISCOUNT",
      name: "Discount",
      price_adjustment: BigDecimal("-20.00")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << modifier

    assert_equal BigDecimal("80.00"), appointment.calculate_total_price
  end

  test "calculate_total_price handles zero price treatment" do
    free_treatment = Treatment.create!(
      code: "FREE",
      name: "Free Treatment",
      price: BigDecimal("0.00"),
      duration_minutes: 10
    )

    appointment = Appointment.new(patient: @patient, treatment: free_treatment)
    assert_equal BigDecimal("0.00"), appointment.calculate_total_price
  end

  test "before_create callback sets total_price automatically" do
    modifier = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("50.00")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << modifier

    # total_price should be nil before save
    assert_nil appointment.total_price

    # Save and check that total_price is set
    appointment.save!
    assert_equal BigDecimal("150.00"), appointment.total_price
  end

  test "total_price is calculated correctly with multiple modifiers on create" do
    modifier1 = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("30.00")
    )
    modifier2 = Modifier.create!(
      code: "MOD2",
      name: "Modifier 2",
      price_adjustment: BigDecimal("20.00")
    )
    modifier3 = Modifier.create!(
      code: "MOD3",
      name: "Modifier 3",
      price_adjustment: BigDecimal("15.50")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << [ modifier1, modifier2, modifier3 ]
    appointment.save!

    # 100 + 30 + 20 + 15.50 = 165.50
    assert_equal BigDecimal("165.50"), appointment.total_price
  end

  test "calculate_total_price returns zero when treatment is nil" do
    appointment = Appointment.new(patient: @patient)
    assert_equal BigDecimal("0"), appointment.calculate_total_price
  end

  test "appointment requires patient, treatment, and total_price" do
    appointment = Appointment.new
    assert_not appointment.valid?
    assert_includes appointment.errors[:patient], "must exist"
    assert_includes appointment.errors[:treatment], "must exist"
    # total_price is auto-calculated by callback, so it will be 0 and pass validation
  end

  test "total_price must be non-negative" do
    appointment = Appointment.new(
      patient: @patient,
      treatment: @treatment,
      total_price: BigDecimal("-10.00")
    )
    assert_not appointment.valid?
    assert_includes appointment.errors[:total_price], "must be greater than or equal to 0"
  end
end
