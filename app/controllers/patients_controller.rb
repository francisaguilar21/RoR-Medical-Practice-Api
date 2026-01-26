class PatientsController < ApplicationController
  # POST /patients
  def create
    # Validate company_name presence
    if patient_params[:company_name].blank?
      return render json: { errors: [ "Company name can't be blank" ] }, status: :unprocessable_entity
    end

    # Use transaction to prevent orphan companies
    ActiveRecord::Base.transaction do
      company = Company.find_or_create_by!(name: patient_params[:company_name].strip.downcase)

      @patient = Patient.new(
        name: patient_params[:name],
        email: patient_params[:email],
        phone: patient_params[:phone],
        company: company
      )

      if @patient.save
        render json: {
          id: @patient.id,
          name: @patient.name,
          email: @patient.email,
          phone: @patient.phone,
          company: {
            id: company.id,
            name: company.name
          }
        }, status: :created
      else
        render json: { errors: @patient.errors.full_messages }, status: :unprocessable_entity
        raise ActiveRecord::Rollback
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: [ e.message ] }, status: :unprocessable_entity
  end

  private

  def patient_params
    params.require(:patient).permit(:name, :email, :phone, :company_name)
  end
end
