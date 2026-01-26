require "test_helper"

class PaymentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @company = Company.create!(name: "test corp")
    @patient = Patient.create!(name: "John Doe", company: @company)
  end

  test "should create payment" do
    assert_difference("Payment.count", 1) do
      post payments_url, params: {
        payment: {
          patient_id: @patient.id,
          amount: "150.50"
        }
      }, as: :json
    end

    assert_response :created
    json = JSON.parse(response.body)
    assert_equal @patient.id, json["patient_id"]
    assert_equal "150.5", json["amount"]
    assert_not_nil json["created_at"]
  end

  test "should return 404 for non-existent patient" do
    post payments_url, params: {
      payment: {
        patient_id: 99999,
        amount: "100.00"
      }
    }, as: :json

    assert_response :not_found
    json = JSON.parse(response.body)
    assert json["errors"].any?
  end

  test "should validate amount is positive" do
    post payments_url, params: {
      payment: {
        patient_id: @patient.id,
        amount: "-50.00"
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json["errors"].any? { |e| e.include?("Amount") }
  end

  test "should validate amount is present" do
    post payments_url, params: {
      payment: {
        patient_id: @patient.id
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json["errors"].any?
  end

  test "should handle zero amount" do
    post payments_url, params: {
      payment: {
        patient_id: @patient.id,
        amount: "0"
      }
    }, as: :json

    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    assert json["errors"].any? { |e| e.include?("Amount") }
  end
end
