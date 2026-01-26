require "test_helper"

class PaymentRecorderTest < ActiveSupport::TestCase
  setup do
    @company = Company.create!(name: "test corp")
    @patient = Patient.create!(name: "John Doe", company: @company)
  end

  test "records payment successfully" do
    params = {
      patient_id: @patient.id,
      amount: "150.50"
    }

    assert_difference("Payment.count", 1) do
      result = PaymentRecorder.new(params).call
      assert result.success?
      assert_equal @patient.id, result.data[:patient_id]
      assert_equal "150.5", result.data[:amount]
      assert_not_nil result.data[:created_at]
    end
  end

  test "fails when patient does not exist" do
    params = {
      patient_id: 99999,
      amount: "100.00"
    }

    result = PaymentRecorder.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("find") || e.include?("Patient") }
  end

  test "fails when amount is negative" do
    params = {
      patient_id: @patient.id,
      amount: "-50.00"
    }

    result = PaymentRecorder.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("Amount") }
  end

  test "fails when amount is zero" do
    params = {
      patient_id: @patient.id,
      amount: "0"
    }

    result = PaymentRecorder.new(params).call
    assert result.failure?
    assert result.errors.any? { |e| e.include?("Amount") }
  end

  test "fails when amount is blank" do
    params = {
      patient_id: @patient.id,
      amount: ""
    }

    result = PaymentRecorder.new(params).call
    assert result.failure?
    assert_includes result.errors, "Amount can't be blank"
  end

  test "fails when patient_id is blank" do
    params = {
      patient_id: nil,
      amount: "100.00"
    }

    result = PaymentRecorder.new(params).call
    assert result.failure?
    assert_includes result.errors, "Patient ID can't be blank"
  end
end
