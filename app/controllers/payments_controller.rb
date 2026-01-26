class PaymentsController < ApplicationController
  include ApiResponses

  # POST /payments
  def create
    result = PaymentRecorder.new(payment_params.to_h.symbolize_keys).call

    if result.success?
      render_success(result.data, status: :created)
    else
      status = result.errors.any? { |e| e.include?("find") } ? :not_found : :unprocessable_entity
      render_error(result.errors, status: status)
    end
  end

  private

  def payment_params
    params.require(:payment).permit(:patient_id, :amount)
  end
end
