class Payment < ApplicationRecord
  belongs_to :patient

  validates :amount, presence: true, numericality: { greater_than: 0 }
end
