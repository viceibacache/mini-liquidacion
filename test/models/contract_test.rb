require "test_helper"

class ContractTest < ActiveSupport::TestCase
  test "requiere un tipo de contrato válido" do
    contract = contracts(:one)
    [ nil, "otro" ].each do |type|
      contract.contract_type = type
      assert_not contract.valid?
      assert contract.errors.key?(:contract_type)
    end
  end

  test "un contrato indefinido requiere sueldo mayor a 400.000 al crear y editar" do
    contract = contracts(:one)
    assert_not contract.update(base_salary: 400_000)
    assert_equal 1, contract.errors[:base_salary].size
    assert contract.update(base_salary: 400_001)

    assert_not contract.dup.tap { |c| c.base_salary = 300_000 }.save
  end

  test "no permite pasar a indefinido con sueldo bajo" do
    contract = contracts(:two)
    assert contract.update(base_salary: 300_000)
    assert_not contract.update(contract_type: "indefinido", end_date: nil)
  end

  test "sin fecha de inicio es inválido aunque tenga fecha de término" do
    contract = contracts(:two)
    contract.start_date = nil
    assert_not contract.valid?
    assert contract.errors.key?(:start_date)
  end
end
