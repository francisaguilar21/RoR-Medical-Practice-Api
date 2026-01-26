class Modifier < ApplicationRecord
  has_many :appointment_modifiers, dependent: :restrict_with_error
  has_many :appointments, through: :appointment_modifiers

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :price_adjustment, presence: true, numericality: true

  before_validation :normalize_code

  private

  def normalize_code
    self.code = code.strip.upcase if code.present?
  end
end
