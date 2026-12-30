# Elimina un contrato y sus novedades, salvo que tenga liquidaciones.
class DeleteContract < ApplicationService
  def initialize(contract:)
    @contract = contract
  end

  def call
    return failure("No se puede eliminar un contrato con liquidaciones.") unless @contract.destroy

    success(@contract)
  end
end
