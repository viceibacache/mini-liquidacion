require "test_helper"

class ContractsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @contract = contracts(:one)
    @employee = @contract.employee
    @valid = { contract_type: "plazo_fijo", base_salary: 900_000, start_date: "2027-01-01", end_date: "2027-06-30" }
  end

  test "muestra ficha y formularios" do
    [ contract_path(@contract), new_employee_contract_path(@employee), edit_contract_path(@contract) ].each do |path|
      get path
      assert_response :success
    end
  end

  test "crea el contrato para el trabajador de la URL e ignora employee_id" do
    assert_difference("@employee.contracts.count") do
      post employee_contracts_path(@employee), params: { contract: @valid.merge(employee_id: employees(:two).id) }
    end
    assert_redirected_to @employee.contracts.order(:id).last
  end

  test "no crea un contrato inválido" do
    assert_no_difference("Contract.count") do
      post employee_contracts_path(@employee), params: { contract: @valid.merge(contract_type: "otro") }
    end
    assert_response :unprocessable_content
  end

  test "muestra el error si un contrato indefinido no supera los 400.000" do
    assert_no_difference("Contract.count") do
      post employee_contracts_path(@employee), params: { contract: @valid.merge(contract_type: "indefinido", base_salary: 400_000) }
    end
    assert_response :unprocessable_content
    assert_select "[role=alert] li", /debe ser mayor a \$400\.000/
  end

  test "responde 404 si el trabajador no existe" do
    post employee_contracts_path(0), params: { contract: @valid }
    assert_response :not_found
  end

  test "actualiza el contrato sin cambiar de trabajador" do
    patch contract_path(@contract), params: { contract: { base_salary: 1_500_000, employee_id: employees(:two).id } }
    assert_redirected_to @contract
    @contract.reload
    assert_equal 1_500_000, @contract.base_salary
    assert_equal @employee, @contract.employee
  end

  test "no actualiza con datos inválidos" do
    patch contract_path(@contract), params: { contract: { base_salary: 0 } }
    assert_response :unprocessable_content
  end

  test "no baja el sueldo de un contrato indefinido a 400.000 o menos" do
    patch contract_path(@contract), params: { contract: { base_salary: 300_000 } }
    assert_response :unprocessable_content
    assert_select "[role=alert] li", 1
  end

  test "elimina un contrato sin liquidaciones" do
    contract = @employee.contracts.create!(@valid)
    assert_difference("Contract.count", -1) { delete contract_path(contract) }
    assert_redirected_to @employee
  end

  test "no elimina un contrato con liquidaciones ni sus novedades" do
    assert_no_difference([ "Contract.count", "PayrollNovelty.count" ]) { delete contract_path(@contract) }
    assert_redirected_to @contract
  end
end
