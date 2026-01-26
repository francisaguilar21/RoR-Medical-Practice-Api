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

    # Save and check that total_price is set by callback
    appointment.save!
    assert_equal BigDecimal("150.00"), appointment.total_price
  end

  test "after_add callback recalculates price when modifiers added to existing appointment" do
    # Create appointment without modifiers
    appointment = Appointment.create!(patient: @patient, treatment: @treatment)
    assert_equal BigDecimal("100.00"), appointment.total_price

    # Add a modifier to existing appointment
    modifier = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("50.00")
    )
    appointment.modifiers << modifier

    # Price should be recalculated automatically
    appointment.reload
    assert_equal BigDecimal("150.00"), appointment.total_price
  end

  test "after_remove callback recalculates price when modifiers removed from existing appointment" do
    # Create appointment with modifiers
    modifier1 = Modifier.create!(
      code: "MOD1",
      name: "Modifier 1",
      price_adjustment: BigDecimal("50.00")
    )
    modifier2 = Modifier.create!(
      code: "MOD2",
      name: "Modifier 2",
      price_adjustment: BigDecimal("30.00")
    )

    appointment = Appointment.new(patient: @patient, treatment: @treatment)
    appointment.modifiers << [ modifier1, modifier2 ]
    appointment.save!
    assert_equal BigDecimal("180.00"), appointment.total_price

    # Remove a modifier
    appointment.modifiers.delete(modifier1)

    # Price should be recalculated automatically
    appointment.reload
    assert_equal BigDecimal("130.00"), appointment.total_price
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

  test "appointment requires patient and treatment" do
    appointment = Appointment.new
    assert_not appointment.valid?
    assert_includes appointment.errors[:patient], "must exist"
    assert_includes appointment.errors[:treatment], "must exist"
    # Note: total_price is auto-set to 0 by callback even when treatment is nil,
    # so it passes validation. The appointment is still invalid due to missing associations.
  end

  test "total_price cannot be manually set to negative value after creation" do
    appointment = Appointment.create!(patient: @patient, treatment: @treatment)

    # Try to manually update to negative value
    appointment.total_price = BigDecimal("-10.00")
    assert_not appointment.valid?
    assert_includes appointment.errors[:total_price], "must be greater than or equal to 0"
  end
end
