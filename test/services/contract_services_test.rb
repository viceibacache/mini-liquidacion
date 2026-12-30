require "test_helper"

class ContractServicesTest < ActiveSupport::TestCase
  setup do
    @employee = employees(:one)
    @contract = Contract.new(contract_type: "plazo_fijo", base_salary: 900_000,
                             start_date: Date.new(2027, 1, 1), end_date: Date.new(2027, 6, 30))
  end

  test "crea el contrato para el trabajador" do
    result = CreateContract.call(employee: @employee, contract: @contract)

    assert result.success?
    assert_equal @employee, result.value.reload.employee
  end

  test "no crea contratos inválidos ni rechazados por el trabajador" do
    [ { base_salary: 0 }, { contract_type: "indefinido", base_salary: 400_000 } ].each do |attributes|
      contract = @contract.dup.tap { |c| c.assign_attributes(attributes) }

      assert_no_difference("Contract.count") do
        result = CreateContract.call(employee: @employee, contract: contract)
        assert result.failure?
        assert_equal contract.errors.full_messages, result.errors
      end
    end
  end

  test "elimina un contrato solo si no tiene liquidaciones" do
    CreateContract.call(employee: @employee, contract: @contract)
    assert DeleteContract.call(contract: @contract).success?
    assert_not Contract.exists?(@contract.id)

    result = DeleteContract.call(contract: contracts(:one))
    assert_equal [ "No se puede eliminar un contrato con liquidaciones." ], result.errors
    assert Contract.exists?(contracts(:one).id)
  end

  test "elimina un trabajador solo si no tiene contratos" do
    employee = Employee.create!(rut: "33333333-3", first_name: "Eva", last_name: "Rojas")
    assert DeleteEmployee.call(employee: employee).success?
    assert_not Employee.exists?(employee.id)

    result = DeleteEmployee.call(employee: @employee)
    assert_equal [ "No se puede eliminar un trabajador con contratos." ], result.errors
    assert Employee.exists?(@employee.id)
  end

  test "lista los períodos no cerrados en que el contrato está vigente" do
    january = PayrollPeriod.create!(year: 2027, month: 1, status: "calculated")

    assert_equal [ january, payroll_periods(:two) ], ListAvailablePeriods.call(contract: contracts(:one)).value
    assert_equal [ payroll_periods(:two) ], ListAvailablePeriods.call(contract: contracts(:two)).value
  end
end
