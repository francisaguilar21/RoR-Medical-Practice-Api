require "test_helper"

class AppointmentsControllerTest < ActionDispatch::IntegrationTest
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

  test "should create appointment without modifiers" do
    assert_difference("Appointment.count", 1) do
      post appointments_url, params: {
        appointment: {
          patient_id: @patient.id,
          treatment_code: "TEST"
        }
      }, as: :json
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal @patient.id, json["patient_id"]
    assert_equal "TEST", json["treatment"]["code"]
    assert_equal "100.0", json["total_price"]
    assert_empty json["modifiers"]
  end

  test "should create appointment with single modifier" do
    assert_difference("Appointment.count", 1) do
      post appointments_url, params: {
        appointment: {
          patient_id: @patient.id,
          treatment_code: "TEST",
          modifier_codes: [ "MOD1" ]
        }
      }, as: :json
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "150.0", json["total_price"]
    assert_equal 1, json["modifiers"].length
    assert_equal "MOD1", json["modifiers"][0]["code"]
  end

  test "should create appointment with multiple modifiers" do
    Modifier.create!(
      code: "MOD2",
      name: "Test Modifier 2",
      price_adjustment: BigDecimal("25.00")
    )

    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "TEST",
        modifier_codes: [ "MOD1", "MOD2" ]
      }
    }, as: :json

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "175.0", json["total_price"]
    assert_equal 2, json["modifiers"].length
  end

  test "should handle case insensitive treatment codes" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "test"
      }
    }, as: :json

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "TEST", json["treatment"]["code"]
  end

  test "should handle case insensitive modifier codes" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "TEST",
        modifier_codes: [ "mod1" ]
      }
    }, as: :json

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal "MOD1", json["modifiers"][0]["code"]
  end

  test "should return 404 for non-existent patient" do
    post appointments_url, params: {
      appointment: {
        patient_id: 99999,
        treatment_code: "TEST"
      }
    }, as: :json

    assert_response :not_found
    json = JSON.parse(response.body)
    assert json["errors"].any?
  end

  test "should return 404 for non-existent treatment" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "INVALID"
      }
    }, as: :json

    assert_response :not_found
    json = JSON.parse(response.body)
    assert json["errors"].any?
  end

  test "should return 422 for invalid modifier codes" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "TEST",
        modifier_codes: [ "MOD1", "INVALID" ]
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json["errors"].any? { |e| e.include?("INVALID") }
  end
  test "should handle missing treatment_code" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert_includes json["errors"], "Treatment code can't be blank"
  end

  test "should handle duplicate modifier codes" do
    post appointments_url, params: {
      appointment: {
        patient_id: @patient.id,
        treatment_code: "TEST",
        modifier_codes: [ "MOD1", "MOD1", "MOD1" ]
      }
    }, as: :json

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal 1, json["modifiers"].length, "Duplicate modifiers should be deduplicated"
    assert_equal "150.0", json["total_price"], "Price should only include modifier once"
  end
end
