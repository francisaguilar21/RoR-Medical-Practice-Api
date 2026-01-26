class AppointmentModifier < ApplicationRecord
  belongs_to :appointment
  belongs_to :modifier

  validates :modifier_id, uniqueness: { scope: :appointment_id }
end
