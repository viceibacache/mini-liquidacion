# Agrega un contrato nuevo a un trabajador. Si falla, los errores quedan también en el contrato.
class CreateContract < ApplicationService
  def initialize(employee:, contract:)
    @employee = employee
    @contract = contract
  end

  def call
    # << guarda el contrato, salvo que falle una validación o lo rechace el before_add de Employee.
    @employee.contracts << @contract

    @contract.persisted? ? success(@contract) : failure(@contract.errors.full_messages)
  end
end
