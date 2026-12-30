class EmployeesController < ApplicationController
  before_action :set_employee, only: %i[ show edit update destroy ]

  def index
    @employees = Employee.order(:last_name, :first_name)
  end

  def show
    @contracts = @employee.contracts.order(start_date: :desc)
  end

  def new
    @employee = Employee.new
  end

  def edit
  end

  def create
    @employee = Employee.new(employee_params)

    if @employee.save
      redirect_to @employee, notice: "Trabajador creado."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @employee.update(employee_params)
      redirect_to @employee, notice: "Trabajador actualizado."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    result = DeleteEmployee.call(employee: @employee)

    if result.success?
      redirect_to employees_path, notice: "Trabajador eliminado.", status: :see_other
    else
      redirect_to @employee, alert: result.errors.to_sentence, status: :see_other
    end
  end

  private

  def set_employee
    @employee = Employee.find(params.expect(:id))
  end

  def employee_params
    params.expect(employee: [ :rut, :first_name, :last_name ])
  end
end
