require "test_helper"

class PayrollNoveltyFormTest < ActiveSupport::TestCase
  test "guarda bonos y descuentos con el monto ingresado" do
    %w[bono descuento].each do |kind|
      form = build_form(kind: kind, amount: "50000")

      assert_difference("PayrollNovelty.count") { assert form.save, form.errors.full_messages.to_sentence }
      novelty = form.novelty.reload
      assert_equal [ kind, 50_000 ], [ novelty.kind, novelty.amount ]
      assert_equal [ contracts(:one), payroll_periods(:two) ], [ novelty.contract, novelty.payroll_period ]
    end
  end

  test "convierte las horas extra a pesos con 50% de recargo" do
    # 1.000.000 / 30 * 28 / 168 * 1,5 = 8.333,33 por hora
    { "10" => 83_333, "1.5" => 12_500, 2 => 16_667 }.each do |hours, amount|
      form = build_form(kind: "horas_extra", hours: hours)

      assert form.save
      assert_equal amount, form.novelty.amount
    end
  end

  test "rechaza montos inválidos" do
    [ nil, "", "abc", "0", "-1", "50.000", "10.5" ].each do |amount|
      assert_invalid :amount, build_form(kind: "bono", amount: amount)
    end
  end

  test "las horas extra requieren horas y no monto" do
    [ nil, "", "abc", "0", "-1" ].each do |hours|
      assert_invalid :hours, build_form(kind: "horas_extra", hours: hours, amount: "50000")
    end
  end

  test "rechaza tipos desconocidos" do
    [ nil, "otro" ].each { |kind| assert_invalid :kind, build_form(kind: kind, amount: "50000") }
  end

  test "requiere contrato y período" do
    assert_invalid :contract, build_form(contract: nil)
    assert_invalid :payroll_period, build_form(payroll_period_id: nil)
  end

  test "rechaza un período cerrado" do
    assert_invalid :payroll_period, build_form(payroll_period_id: payroll_periods(:one).id)
  end

  test "rechaza un contrato no vigente en el período" do
    contracts(:one).update!(end_date: Date.new(2026, 11, 30))

    assert_invalid :contract, build_form
  end

  private

  def build_form(**attributes)
    PayrollNoveltyForm.new(contract: contracts(:one), payroll_period_id: payroll_periods(:two).id,
                           kind: "bono", amount: "50000", **attributes)
  end

  def assert_invalid(attribute, form)
    assert_no_difference("PayrollNovelty.count") { assert_not form.save }
    assert_equal [ attribute ], form.errors.attribute_names
  end
end
