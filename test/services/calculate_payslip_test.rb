require "test_helper"

class CalculatePayslipTest < ActiveSupport::TestCase
  setup do
    @contract = contracts(:one)
    @period = payroll_periods(:two)
  end

  test "crea la liquidación con sueldo base e impuesto" do
    result = calculate

    assert result.success?, result.errors.to_sentence
    payslip = result.value.reload
    assert_equal 1_000_000, payslip.taxable_total
    assert_equal 730_000, payslip.net_total
    assert_equal({ "sueldo_base" => 1_000_000, "impuesto" => 270_000 }, payslip.lines.pluck(:code, :amount).to_h)
    assert payslip.lines.find_by!(code: "impuesto").legal_deduction?
  end

  test "suma los bonos del contrato al imponible y recalcula sin duplicar" do
    calculate
    add_novelty("bono", 50_000)

    assert_no_difference "Payslip.count" do
      payslip = calculate.value.reload
      assert_equal 1_050_000, payslip.taxable_total
      assert_equal 766_500, payslip.net_total
      assert_equal %w[bono impuesto sueldo_base], payslip.lines.pluck(:code).sort
    end
  end

  test "redondea el impuesto a pesos enteros" do
    @contract.update!(base_salary: 1_000_013)

    assert_equal 730_009, calculate.value.net_total # impuesto: 270.003,51
  end

  test "paga proporcional sobre 30 días si el contrato empieza a mitad de mes" do
    @contract.update!(start_date: Date.new(2026, 12, 16))
    add_novelty("bono", 50_000)

    payslip = calculate.value
    base = payslip.lines.find { |line| line.code == "sueldo_base" }
    assert_equal 500_000, base.amount
    assert_equal "Sueldo base (15 días)", base.description
    assert_equal 550_000, payslip.taxable_total # el bono no se prorratea
    assert_equal 401_500, payslip.net_total
  end

  test "paga proporcional si el contrato termina antes de fin de mes" do
    @contract.update!(end_date: Date.new(2026, 12, 15))

    assert_equal 500_000, calculate.value.taxable_total
  end

  test "trata todo mes completo como 30 días" do
    february = PayrollPeriod.create!(year: 2027, month: 2)

    { @period => Date.new(2026, 12, 31), february => Date.new(2027, 2, 28) }.each do |period, end_date|
      @period = period
      @contract.update!(start_date: end_date.beginning_of_month, end_date: end_date)
      assert_equal 1_000_000, calculate.value.taxable_total
    end
  end

  test "paga un día si el contrato empieza el 31" do
    @contract.update!(start_date: Date.new(2026, 12, 31))

    assert_equal 33_333, calculate.value.taxable_total
  end

  test "no modifica un período cerrado" do
    @period = payroll_periods(:one)

    assert_failure "El período está cerrado", calculate
  end

  test "rechaza un contrato no vigente en el período" do
    @contract.update!(start_date: Date.new(2027, 1, 1))
    assert_failure "El contrato no está vigente en el período", calculate

    @contract.update!(start_date: Date.new(2026, 1, 1), end_date: Date.new(2026, 11, 30))
    assert_failure "El contrato no está vigente en el período", calculate
  end

  test "suma horas extra al imponible y resta descuentos después del impuesto" do
    add_novelty("horas_extra", 100_000)
    add_novelty("descuento", 30_000)

    payslip = calculate.value.reload
    assert_equal 1_100_000, payslip.taxable_total
    assert_equal 773_000, payslip.net_total # 1.100.000 - 297.000 - 30.000
    assert payslip.lines.find_by!(code: "horas_extra").taxable_income?
    assert payslip.lines.find_by!(code: "descuento").other_deduction?
  end

  test "si los descuentos superan el líquido falla y conserva la liquidación anterior" do
    payslip = calculate.value
    novelty = add_novelty("descuento", 730_001)

    assert_failure "Los descuentos superan el líquido a pagar", calculate
    assert_equal 730_000, payslip.reload.net_total
    assert_equal 2, payslip.lines.count

    novelty.update!(amount: 730_000)
    assert_equal 0, calculate.value.net_total
  end

  test "incluye lo ingresado con PayrollNoveltyForm" do
    PayrollNoveltyForm::KINDS.each_key do |kind|
      form = PayrollNoveltyForm.new(contract: @contract, payroll_period_id: @period.id, kind: kind, hours: 10, amount: 50_000)
      assert form.save
    end

    assert_equal 777_333, calculate.value.net_total # 1.133.333 - 306.000 - 50.000
  end

  test "rechaza novedades sin regla de cálculo" do
    add_novelty("ausencia", 20_000)

    assert_failure "Novedades sin regla de cálculo: ausencia", calculate
  end

  private

  def calculate
    CalculatePayslip.call(contract: @contract, period: @period)
  end

  def add_novelty(kind, amount)
    PayrollNovelty.create!(contract: @contract, payroll_period: @period, kind: kind, amount: amount)
  end

  def assert_failure(message, result)
    assert result.failure?
    assert_equal [ message ], result.errors
  end
end
