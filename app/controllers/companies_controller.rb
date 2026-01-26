class CompaniesController < ApplicationController
  # GET /companies/balances
  def balances
    companies = Company.includes(:appointments, :payments).all

    balances = companies.map do |company|
      {
        name: company.name,
        outstanding_balance: company.outstanding_balance.to_f
      }
    end

    render json: { companies: balances }, status: :ok
  end
end
