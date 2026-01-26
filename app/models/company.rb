class Company < ApplicationRecord
  has_many :patients, dependent: :destroy
  has_many :appointments, through: :patients
  has_many :payments, through: :patients

  validates :name, presence: true, uniqueness: true

  # Normalize name for case-insensitive uniqueness
  before_validation :normalize_name

  # Calculate outstanding balance: total appointment costs - total payments
  def outstanding_balance
    total_appointments = appointments.sum(:total_price) || BigDecimal("0")
    total_payments = payments.sum(:amount) || BigDecimal("0")

    total_appointments - total_payments
  end

  private

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end
end
