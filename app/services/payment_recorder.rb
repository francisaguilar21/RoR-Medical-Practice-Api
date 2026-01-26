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
    return validation_failure if @errors.any?

    record_payment
  rescue ActiveRecord::RecordNotFound => e
    @errors << e.message
    not_found_failure
  rescue StandardError => e
    @errors << e.message
    validation_failure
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
      validation_failure
    end
  end

  def success
    ServiceResult.new(success: true, data: payment_response, errors: [], error_type: nil)
  end

  def validation_failure
    ServiceResult.new(success: false, data: nil, errors: @errors, error_type: :validation_error)
  end

  def not_found_failure
    ServiceResult.new(success: false, data: nil, errors: @errors, error_type: :not_found)
  end

  def payment_response
    {
      id: @payment.id,
      patient_id: @payment.patient_id,
      amount: @payment.amount.to_s,
      created_at: @payment.created_at
    }
  end
end
