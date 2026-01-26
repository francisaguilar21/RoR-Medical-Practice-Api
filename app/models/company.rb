class Company < ApplicationRecord
  has_many :patients, dependent: :destroy
  has_many :appointments, through: :patients
  has_many :payments, through: :patients

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  # Normalize name to be case-insensitive for lookups
  before_validation :normalize_name

  private

  def normalize_name
    self.name = name.strip if name.present?
  end
end
