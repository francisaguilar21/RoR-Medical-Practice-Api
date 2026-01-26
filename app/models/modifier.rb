class Modifier < ApplicationRecord
  has_many :appointment_modifiers, dependent: :restrict_with_error
  has_many :appointments, through: :appointment_modifiers

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :price_adjustment, presence: true, numericality: true
end
