class Company < ApplicationRecord
  has_many :patients, dependent: :destroy
  has_many :appointments, through: :patients
  has_many :payments, through: :patients

  validates :name, presence: true, uniqueness: true

  # Normalize name for case-insensitive uniqueness
  before_validation :normalize_name

  private

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end
end
