class PayrollNoveltiesController < ApplicationController
  before_action :set_contract

  def new
    @form = PayrollNoveltyForm.new(contract: @contract)
    set_periods
  end

  def create
    @form = PayrollNoveltyForm.new(contract: @contract, **novelty_params)

    if @form.save
      redirect_to @contract, notice: "Novedad creada."
    else
      set_periods
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_contract
    @contract = Contract.find(params.expect(:contract_id))
  end

  def set_periods
    @periods = ListAvailablePeriods.call(contract: @contract).value
  end

  def novelty_params
    params.expect(payroll_novelty: [ :payroll_period_id, :kind, :hours, :amount ]).to_h.symbolize_keys
  end
end
