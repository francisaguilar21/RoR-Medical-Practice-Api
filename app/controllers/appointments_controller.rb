class AppointmentsController < ApplicationController
  # POST /appointments
  def create
    # Validate required parameters
    if appointment_params[:treatment_code].blank?
      return render json: { errors: [ "Treatment code can't be blank" ] }, status: :unprocessable_entity
    end

    patient = Patient.find(appointment_params[:patient_id])
    treatment = Treatment.find_by!(code: appointment_params[:treatment_code].upcase)

    @appointment = Appointment.new(
      patient: patient,
      treatment: treatment
    )

    # Add modifiers if provided
    if appointment_params[:modifier_codes].present?
      # Normalize and deduplicate modifier codes
      modifier_codes = appointment_params[:modifier_codes].map(&:upcase).uniq
      modifiers = Modifier.where(code: modifier_codes)

      if modifiers.count != modifier_codes.count
        missing_codes = modifier_codes - modifiers.pluck(:code)
        return render json: {
          errors: [ "One or more modifier codes not found: #{missing_codes.join(', ')}" ]
        }, status: :unprocessable_entity
      end

      @appointment.modifiers = modifiers
    end

    if @appointment.save
      render json: {
        id: @appointment.id,
        patient_id: @appointment.patient_id,
        treatment: {
          code: treatment.code,
          name: treatment.name,
          price: treatment.price
        },
        modifiers: @appointment.modifiers.map { |m|
          { code: m.code, name: m.name, price_adjustment: m.price_adjustment }
        },
        total_price: @appointment.total_price,
        created_at: @appointment.created_at
      }, status: :created
    else
      render json: { errors: @appointment.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound => e
    render json: { errors: [ e.message ] }, status: :not_found
  end

  private

  def appointment_params
    params.require(:appointment).permit(:patient_id, :treatment_code, modifier_codes: [])
  end
end
