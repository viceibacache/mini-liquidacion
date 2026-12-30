require "test_helper"

class EmployeeTest < ActiveSupport::TestCase
  test "solo agrega contratos indefinidos con sueldo mayor a 400.000" do
    employee = employees(:one)

    assert_no_difference("Contract.count") { employee.contracts << build_contract("indefinido", 400_000) }
    assert_difference("Contract.count") { employee.contracts << build_contract("indefinido", 400_001) }
  end

  test "el mínimo no aplica a otros tipos de contrato" do
    assert_difference("Contract.count") { employees(:one).contracts << build_contract("plazo_fijo", 300_000) }
  end

  private

  def build_contract(type, salary)
    Contract.new(contract_type: type, base_salary: salary, start_date: Date.new(2027, 1, 1))
  end
end
