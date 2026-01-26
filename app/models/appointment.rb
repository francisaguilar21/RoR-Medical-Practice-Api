class Appointment < ApplicationRecord
  belongs_to :patient
  belongs_to :treatment
  has_many :appointment_modifiers, dependent: :destroy
  has_many :modifiers, through: :appointment_modifiers, after_add: :recalculate_price, after_remove: :recalculate_price

  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_total_price, on: :create

  # Calculate total price: base treatment price + sum of all modifier adjustments
  def calculate_total_price
    return BigDecimal("0") unless treatment

    base_price = treatment.price

    # Use loaded modifiers (in-memory) if available, otherwise query database
    modifiers_total = if modifiers.loaded?
                        modifiers.sum(&:price_adjustment)
    else
                        modifiers.sum(:price_adjustment)
    end

    base_price + modifiers_total
  end

  private

  def set_total_price
    self.total_price = calculate_total_price
  end

  def recalculate_price(_modifier = nil)
    # Recalculate and update price when modifiers are added or removed
    return unless persisted?

    new_price = calculate_total_price
    update!(total_price: new_price) if total_price != new_price
  end
end
