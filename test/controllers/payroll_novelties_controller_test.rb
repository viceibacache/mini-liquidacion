require "test_helper"

class PayrollNoveltiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @contract = contracts(:one)
    @period = payroll_periods(:two)
  end

  test "el formulario ofrece solo períodos no cerrados" do
    get new_contract_payroll_novelty_path(@contract)

    assert_response :success
    assert_select "select[name='payroll_novelty[payroll_period_id]'] option[value]:not([value=''])", 1
    assert_select "option[value='#{@period.id}']", "12-2026"
  end

  test "avisa si no hay períodos disponibles" do
    @period.closed!
    get new_contract_payroll_novelty_path(@contract)

    assert_response :success
    assert_select "form.novelty-form", 0
    assert_select "p", "No hay períodos disponibles para este contrato."
  end

  test "crea horas extra y las muestra en la ficha del contrato de la URL" do
    assert_difference("@contract.payroll_novelties.count") do
      create_novelty(kind: "horas_extra", hours: "10", amount: "", contract_id: contracts(:two).id)
    end

    assert_redirected_to @contract
    follow_redirect!
    assert_select "[role=status]", "Novedad creada."
    assert_select "td", "Horas extra"
    assert_select "td", "$83.333"
  end

  test "muestra los errores y conserva lo ingresado" do
    assert_no_difference("PayrollNovelty.count") { create_novelty(kind: "descuento", amount: "-5") }

    assert_response :unprocessable_content
    assert_select "[role=alert] li", 1
    assert_select "option[value=descuento][selected]"
    assert_select "input[name='payroll_novelty[amount]'][value='-5']"
  end

  test "no crea novedades en un período cerrado" do
    assert_no_difference("PayrollNovelty.count") do
      create_novelty(kind: "bono", amount: "50000", payroll_period_id: payroll_periods(:one).id)
    end

    assert_response :unprocessable_content
    assert_select "[role=alert] li", /está cerrado/
  end

  test "responde 404 si el contrato no existe" do
    get new_contract_payroll_novelty_path(0)
    assert_response :not_found
  end

  private

  def create_novelty(**attributes)
    post contract_payroll_novelties_path(@contract),
         params: { payroll_novelty: { payroll_period_id: @period.id, **attributes } }
  end
end
