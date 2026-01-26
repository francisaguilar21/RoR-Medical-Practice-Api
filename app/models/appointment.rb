class Appointment < ApplicationRecord
  belongs_to :patient
  belongs_to :treatment
  has_many :appointment_modifiers, dependent: :destroy
  has_many :modifiers, through: :appointment_modifiers

  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
