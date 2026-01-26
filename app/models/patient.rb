class Patient < ApplicationRecord
  belongs_to :company
  has_many :appointments, dependent: :destroy
  has_many :payments, dependent: :destroy

  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
end
