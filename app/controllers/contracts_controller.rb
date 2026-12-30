class ContractsController < ApplicationController
  before_action :set_employee, only: %i[ new create ]
  before_action :set_contract, only: %i[ show edit update destroy ]

  def show
  end

  def new
    @contract = @employee.contracts.build
  end

  def edit
  end

  def create
    @contract = Contract.new(contract_params)
    # << guarda el contrato, salvo que falle una validación o lo rechace el before_add de Employee.
    @employee.contracts << @contract

    if @contract.persisted?
      redirect_to @contract, notice: "Contrato creado."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @contract.update(contract_params)
      redirect_to @contract, notice: "Contrato actualizado."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @contract.destroy
      redirect_to @contract.employee, notice: "Contrato eliminado.", status: :see_other
    else
      redirect_to @contract, alert: "No se puede eliminar un contrato con liquidaciones.", status: :see_other
    end
  end

  private

  def set_employee
    @employee = Employee.find(params.expect(:employee_id))
  end

  def set_contract
    @contract = Contract.find(params.expect(:id))
  end

  # employee_id no se permite: el trabajador viene de la URL y no cambia al editar.
  def contract_params
    params.expect(contract: [ :contract_type, :base_salary, :start_date, :end_date ])
  end
end
