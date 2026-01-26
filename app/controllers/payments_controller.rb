class PaymentsController < ApplicationController
  # POST /payments
  def create
    patient = Patient.find(payment_params[:patient_id])

    @payment = Payment.new(
      patient: patient,
      amount: payment_params[:amount]
    )

    if @payment.save
      render json: {
        id: @payment.id,
        patient_id: @payment.patient_id,
        amount: @payment.amount,
        created_at: @payment.created_at
      }, status: :created
    else
      render json: { errors: @payment.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound => e
    render json: { errors: [ e.message ] }, status: :not_found
  end

  private

  def payment_params
    params.require(:payment).permit(:patient_id, :amount)
  end
end
