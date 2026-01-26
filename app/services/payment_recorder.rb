# Service object for recording payments
# Handles validation and payment creation
class PaymentRecorder
  attr_reader :payment, :errors

  def initialize(params)
    @params = params
    @errors = []
    @payment = nil
  end

  def call
    validate_params
    return failure if @errors.any?

    record_payment
  rescue ActiveRecord::RecordNotFound => e
    @errors << e.message
    failure
  rescue StandardError => e
    @errors << e.message
    failure
  end

  def success?
    @errors.empty? && @payment&.persisted?
  end

  private

  def validate_params
    @errors << "Patient ID can't be blank" if @params[:patient_id].blank?
    @errors << "Amount can't be blank" if @params[:amount].blank?
  end

  def record_payment
    patient = Patient.find(@params[:patient_id])

    @payment = Payment.new(
      patient: patient,
      amount: @params[:amount]
    )

    if @payment.save
      success
    else
      @errors = @payment.errors.full_messages
      failure
    end
  end

  def success
    Result.new(success: true, data: payment_response, errors: [])
  end

  def failure
    Result.new(success: false, data: nil, errors: @errors)
  end

  def payment_response
    {
      id: @payment.id,
      patient_id: @payment.patient_id,
      amount: @payment.amount.to_s,
      created_at: @payment.created_at
    }
  end

  # Result object for service responses
  class Result
    attr_reader :data, :errors

    def initialize(success:, data:, errors:)
      @success = success
      @data = data
      @errors = errors
    end

    def success?
      @success
    end

    def failure?
      !@success
    end
  end
end
