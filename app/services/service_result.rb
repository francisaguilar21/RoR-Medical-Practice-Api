# Shared Result object for service responses
# Provides consistent interface across all service objects
class ServiceResult
  attr_reader :data, :errors, :error_type

  def initialize(success:, data:, errors:, error_type: nil)
    @success = success
    @data = data
    @errors = errors
    @error_type = error_type # :not_found, :validation_error, nil (for success)
  end

  def success?
    @success
  end

  def failure?
    !@success
  end

  def not_found?
    @error_type == :not_found
  end

  def validation_error?
    @error_type == :validation_error
  end
end
