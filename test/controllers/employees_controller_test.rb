require "test_helper"

class EmployeesControllerTest < ActionDispatch::IntegrationTest
  setup { @employee = employees(:one) }

  test "muestra listado, ficha y formularios" do
    [ root_path, employees_path, employee_path(@employee), new_employee_path, edit_employee_path(@employee) ].each do |path|
      get path
      assert_response :success
    end
  end

  test "crea un trabajador" do
    assert_difference("Employee.count") do
      post employees_path, params: { employee: { rut: "12345678-5", first_name: "Eva", last_name: "Díaz" } }
    end
    assert_redirected_to Employee.find_by!(rut: "12345678-5")
  end

  test "no crea un trabajador con RUT repetido" do
    assert_no_difference("Employee.count") do
      post employees_path, params: { employee: { rut: @employee.rut, first_name: "Eva", last_name: "Díaz" } }
    end
    assert_response :unprocessable_content
  end

  test "responde 400 si falta la clave employee" do
    post employees_path, params: {}
    assert_response :bad_request
  end

  test "actualiza un trabajador" do
    patch employee_path(@employee), params: { employee: { first_name: "Anita" } }
    assert_redirected_to @employee
    assert_equal "Anita", @employee.reload.first_name
  end

  test "no actualiza con datos inválidos" do
    patch employee_path(@employee), params: { employee: { first_name: "" } }
    assert_response :unprocessable_content
  end

  test "elimina un trabajador sin contratos" do
    employee = Employee.create!(rut: "12345678-5", first_name: "Eva", last_name: "Díaz")
    assert_difference("Employee.count", -1) { delete employee_path(employee) }
    assert_redirected_to employees_path
  end

  test "no elimina un trabajador con contratos" do
    assert_no_difference("Employee.count") { delete employee_path(@employee) }
    assert_redirected_to @employee
    follow_redirect!
    assert_select "[role=alert]"
  end
end
