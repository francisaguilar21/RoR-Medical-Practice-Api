class PatientsController < ApplicationController
  include ApiResponses

  # POST /patients
  def create
    result = PatientCreator.new(patient_params.to_h.symbolize_keys).call

    if result.success?
      render_success(result.data, status: :created)
    else
      render_error(result.errors, status: :unprocessable_entity)
    end
  end

  private

  def patient_params
    params.require(:patient).permit(:name, :email, :phone, :company_name)
  end
end
