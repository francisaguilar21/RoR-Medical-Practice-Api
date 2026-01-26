require "test_helper"

class AppointmentCreatorTest < ActiveSupport::TestCase
  setup do
    @company = Company.create!(name: "test corp")
    @patient = Patient.create!(name: "John Doe", company: @company)
    @treatment = Treatment.create!(
      code: "TEST",
      name: "Test Treatment",
      price: BigDecimal("100.00"),
      duration_minutes: 30
    )
    @modifier = Modifier.create!(
      code: "MOD1",
      name: "Test Modifier",
      price_adjustment: BigDecimal("50.00")
    )
  end

  test "creates appointment without modifiers" do
    params = {
      patient_id: @patient.id,
      treatment_code: "TEST"
    }

    assert_difference("Appointment.count", 1) do
      result = AppointmentCreator.new(params).call
      assert result.success?
      assert_equal @patient.id, result.data[:patient_id]
      assert_equal "TEST", result.data[:treatment][:code]
      assert_equal "100.0", result.data[:total_price]
      assert_empty result.data[:modifiers]
    end
  end

  test "creates appointment with single modifier" do
    params = {
      patient_id: @patient.id,
      treatment_code: "TEST",
      modifier_codes: [ "MOD1" ]
    }

    result = AppointmentCreator.new(params).call
    assert result.success?
    assert_equal "150.0", result.data[:total_price]
    assert_equal 1, result.data[:modifiers].length
    assert_equal "MOD1", result.data[:modifiers][0][:code]
  end

  test "handles case insensitive treatment codes" do
    params = {
      patient_id: @patient.id,
      treatment_code: "test"
    }

    result = AppointmentCreator.new(params).call
    assert result.success?
    assert_equal "TEST", result.data[:treatment][:code]
  end

  test "handles case insensitive modifier codes" do
    params = {
      patient_id: @patient.id,
      treatment_code: "TEST",
      modifier_codes: [ "mod1" ]
    }

    result = AppointmentCreator.new(params).call
    assert result.success?
    assert_equal "MOD1", result.data[:modifiers][0][:code]
  end

  test "handles duplicate modifier codes" do
    params = {
      patient_id: @patient.id,
      treatment_code: "TEST",
      modifier_codes: [ "MOD1", "MOD1", "MOD1" ]
    }

    result = AppointmentCreator.new(params).call
    assert result.success?
    assert_equal 1, result.data[:modifiers].length
    assert_equal "150.0", result.data[:total_price]
  end

  test "fails when patient does not exist" do
    params = {
      patient_id: 99999,
      treatment_code: "TEST"
    }

    result = AppointmentCreator.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("find") || e.include?("Patient") }
  end

  test "fails when treatment code does not exist" do
    params = {
      patient_id: @patient.id,
      treatment_code: "INVALID"
    }

    result = AppointmentCreator.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("find") || e.include?("Treatment") }
  end

  test "fails when modifier codes are invalid" do
    params = {
      patient_id: @patient.id,
      treatment_code: "TEST",
      modifier_codes: [ "INVALID1", "INVALID2" ]
    }

    result = AppointmentCreator.new(params).call
    assert result.failure?
    assert_includes result.errors.first, "One or more modifier codes not found: INVALID1, INVALID2"
  end

  test "fails when patient_id is blank" do
    params = {
      patient_id: nil,
      treatment_code: "TEST"
    }

    result = AppointmentCreator.new(params).call
    assert result.failure?
    assert_includes result.errors, "Patient ID can't be blank"
  end

  test "fails when treatment_code is blank" do
    params = {
      patient_id: @patient.id,
      treatment_code: ""
    }

    result = AppointmentCreator.new(params).call
    assert result.failure?
    assert_includes result.errors, "Treatment code can't be blank"
  end
end
