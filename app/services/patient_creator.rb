# Service object for creating patients with their associated companies
# Handles validation, transaction safety, and company find_or_create logic
class PatientCreator
  attr_reader :patient, :errors

  def initialize(params)
    @params = params
    @errors = []
    @patient = nil
  end

  def call
    validate_params
    return validation_failure if @errors.any?

    create_patient_with_company
  rescue ActiveRecord::RecordInvalid => e
    @errors << e.message
    validation_failure
  rescue StandardError => e
    @errors << e.message
    validation_failure
  end

  def success?
    @errors.empty? && @patient&.persisted?
  end

  private

  def validate_params
    # Strip and normalize company_name before validation
    company_name = @params[:company_name].to_s.strip
    @params[:company_name] = company_name

    @errors << "Company name can't be blank" if company_name.blank?
    @errors << "Name can't be blank" if @params[:name].blank?
  end

  def create_patient_with_company
    # Use transaction to prevent orphan companies if patient validation fails
    ActiveRecord::Base.transaction do
      company = find_or_create_company
      @patient = build_patient(company)

      if @patient.save
        return success
      else
        @errors = @patient.errors.full_messages
        raise ActiveRecord::Rollback
      end
    end

    # Only reached if transaction rolled back
    validation_failure
  end

  def find_or_create_company
    Company.find_or_create_by!(name: @params[:company_name].downcase)
  end

  def build_patient(company)
    Patient.new(
      name: @params[:name],
      email: @params[:email],
      phone: @params[:phone],
      company: company
    )
  end

  def success
    ServiceResult.new(success: true, data: patient_response, errors: [], error_type: nil)
  end

  def validation_failure
    ServiceResult.new(success: false, data: nil, errors: @errors, error_type: :validation_error)
  end

  def patient_response
    {
      id: @patient.id,
      name: @patient.name,
      email: @patient.email,
      phone: @patient.phone,
      company: {
        id: @patient.company.id,
        name: @patient.company.name
      }
    }
  end
end
