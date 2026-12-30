require "test_helper"

class PayrollPeriodTest < ActiveSupport::TestCase
  test "requiere un estado válido" do
    period = payroll_periods(:one)
    period.status = "otro"
    assert_not period.valid?
    assert period.errors.key?(:status)
  end
end
