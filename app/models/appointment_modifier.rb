class AppointmentModifier < ApplicationRecord
  belongs_to :appointment
  belongs_to :modifier
end
