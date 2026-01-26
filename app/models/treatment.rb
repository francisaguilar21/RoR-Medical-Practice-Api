class Treatment < ApplicationRecord
  has_many :appointments, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0, allow_nil: true }

  before_validation :normalize_code

  private

  def normalize_code
    self.code = code.strip.upcase if code.present?
  end
end
