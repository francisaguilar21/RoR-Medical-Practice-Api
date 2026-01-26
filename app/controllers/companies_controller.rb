class CompaniesController < ApplicationController
  # GET /companies/balances
  def balances
    # Pre-aggregate appointment totals per company
    appointment_totals = Appointment
      .joins(patient: :company)
      .group("companies.id")
      .sum(:total_price)

    # Pre-aggregate payment totals per company
    payment_totals = Payment
      .joins(patient: :company)
      .group("companies.id")
      .sum(:amount)

    # Build balances from aggregated data
    balances = Company.all.map do |company|
      total_appointments = appointment_totals[company.id] || BigDecimal("0")
      total_payments = payment_totals[company.id] || BigDecimal("0")
      outstanding_balance = (total_appointments - total_payments).to_f

      {
        name: company.name,
        outstanding_balance: outstanding_balance
      }
    end

    render json: { companies: balances }, status: :ok
  end
end
