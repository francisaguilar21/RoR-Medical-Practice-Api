class Appointment < ApplicationRecord
  belongs_to :patient
  belongs_to :treatment
  has_many :appointment_modifiers, dependent: :destroy
  has_many :modifiers, through: :appointment_modifiers

  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_total_price, on: :create, if: -> { total_price.nil? }
  after_save :update_total_price_if_modifiers_changed

  # Calculate total price: base treatment price + sum of all modifier adjustments
  def calculate_total_price
    return BigDecimal("0") unless treatment

    base_price = treatment.price || BigDecimal("0")

    # Use loaded modifiers if they exist, otherwise query the database
    if modifiers.loaded?
      modifiers_total = modifiers.sum { |m| m.price_adjustment || BigDecimal("0") }
    else
      modifiers_total = modifiers.sum(:price_adjustment) || BigDecimal("0")
    end

    base_price + modifiers_total
  end

  private

  def set_total_price
    self.total_price = calculate_total_price
  end

  def update_total_price_if_modifiers_changed
    # Recalculate after save if modifiers were added
    if modifiers.any? && total_price != calculate_total_price
      update_column(:total_price, calculate_total_price)
    end
  end
end
