# Concern for standardizing API responses across all controllers
module ApiResponses
  extend ActiveSupport::Concern

  private

  # Render a successful response with data
  def render_success(data, status: :ok)
    render json: data, status: status
  end

  # Render an error response with error messages
  def render_error(errors, status: :unprocessable_entity)
    error_array = errors.is_a?(Array) ? errors : [ errors ]
    render json: { errors: error_array }, status: status
  end

  # Render a not found error
  def render_not_found(message = "Resource not found")
    render json: { errors: [ message ] }, status: :not_found
  end

  # Render validation errors from an ActiveRecord model
  def render_validation_errors(model)
    render_error(model.errors.full_messages, status: :unprocessable_entity)
  end
end
