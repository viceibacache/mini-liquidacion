# Períodos en que se pueden ingresar novedades a un contrato: no cerrados y con el contrato vigente.
class ListAvailablePeriods < ApplicationService
  def initialize(contract:)
    @contract = contract
  end

  def call
    periods = PayrollPeriod.not_closed.order(year: :desc, month: :desc)

    success(periods.select { |period| @contract.active_in?(period) })
  end
end
