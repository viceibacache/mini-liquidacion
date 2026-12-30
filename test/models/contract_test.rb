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

  test "sin fecha de inicio es inválido aunque tenga fecha de término" do
    contract = contracts(:two)
    contract.start_date = nil
    assert_not contract.valid?
    assert contract.errors.key?(:start_date)
  end
end
