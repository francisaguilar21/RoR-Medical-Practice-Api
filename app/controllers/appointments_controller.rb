class AppointmentsController < ApplicationController
  include ApiResponses

  # POST /appointments
  def create
    result = AppointmentCreator.new(appointment_params.to_h.symbolize_keys).call

    if result.success?
      render_success(result.data, status: :created)
    else
      status = result.errors.any? { |e| e.include?("find") } ? :not_found : :unprocessable_entity
      render_error(result.errors, status: status)
    end
  end

  private

  def appointment_params
    params.require(:appointment).permit(:patient_id, :treatment_code, modifier_codes: [])
  end
end
