# Elimina un trabajador, salvo que tenga contratos.
class DeleteEmployee < ApplicationService
  def initialize(employee:)
    @employee = employee
  end

  def call
    return failure("No se puede eliminar un trabajador con contratos.") unless @employee.destroy

    success(@employee)
  end
end
