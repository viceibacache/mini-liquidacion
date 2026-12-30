require "test_helper"

class PayslipTest < ActiveSupport::TestCase
  test "requiere los totales" do
    payslip = Payslip.new(contract: contracts(:one), payroll_period: payroll_periods(:two))
    assert_not payslip.valid?
    assert_equal [ :net_total, :taxable_total ], payslip.errors.attribute_names.sort
  end

  test "permite una sola liquidación por contrato y período" do
    duplicate = payslips(:one).dup
    assert_not duplicate.valid?
    assert duplicate.errors.key?(:contract_id)

    duplicate.payroll_period = payroll_periods(:two)
    assert duplicate.valid?
  end
end
