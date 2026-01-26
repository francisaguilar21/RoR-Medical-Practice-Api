# Service object for creating appointments with treatments and modifiers
# Handles validation, treatment/modifier lookup, and price calculation
class AppointmentCreator
  attr_reader :appointment, :errors

  def initialize(params)
    @params = params
    @errors = []
    @appointment = nil
  end

  def call
    validate_params
    return validation_failure if @errors.any?

    create_appointment
  rescue ActiveRecord::RecordNotFound => e
    @errors << e.message
    not_found_failure
  rescue StandardError => e
    @errors << e.message
    validation_failure
  end

  def success?
    @errors.empty? && @appointment&.persisted?
  end

  private

  def validate_params
    # Strip and normalize treatment_code before validation
    treatment_code = @params[:treatment_code].to_s.strip
    @params[:treatment_code] = treatment_code

    @errors << "Treatment code can't be blank" if treatment_code.blank?
    @errors << "Patient ID can't be blank" if @params[:patient_id].blank?
  end

  def create_appointment
    patient = Patient.find(@params[:patient_id])
    treatment = Treatment.find_by!(code: @params[:treatment_code].upcase)

    @appointment = Appointment.new(
      patient: patient,
      treatment: treatment
    )

    # Check for modifier errors before saving
    assign_modifiers if @params[:modifier_codes].present?
    return validation_failure if @errors.any?

    if @appointment.save
      success
    else
      @errors = @appointment.errors.full_messages
      validation_failure
    end
  end

  def assign_modifiers
    # Normalize and deduplicate modifier codes
    modifier_codes = @params[:modifier_codes].map(&:upcase).uniq
    modifiers = Modifier.where(code: modifier_codes)

    # Validate all requested modifiers exist
    if modifiers.count != modifier_codes.count
      missing_codes = modifier_codes - modifiers.pluck(:code)
      @errors << "One or more modifier codes not found: #{missing_codes.join(', ')}"
      return
    end

    @appointment.modifiers = modifiers
  end

  def success
    ServiceResult.new(success: true, data: appointment_response, errors: [], error_type: nil)
  end

  def validation_failure
    ServiceResult.new(success: false, data: nil, errors: @errors, error_type: :validation_error)
  end

  def not_found_failure
    ServiceResult.new(success: false, data: nil, errors: @errors, error_type: :not_found)
  end

  def appointment_response
    {
      id: @appointment.id,
      patient_id: @appointment.patient_id,
      treatment: {
        code: @appointment.treatment.code,
        name: @appointment.treatment.name,
        price: @appointment.treatment.price.to_s
      },
      modifiers: @appointment.modifiers.map { |m|
        { code: m.code, name: m.name, price_adjustment: m.price_adjustment.to_s }
      },
      total_price: @appointment.total_price.to_s,
      created_at: @appointment.created_at
    }
  end
end
