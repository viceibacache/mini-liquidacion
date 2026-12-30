require "test_helper"

class PayrollNoveltyTest < ActiveSupport::TestCase
  test "requiere tipo y monto" do
    novelty = PayrollNovelty.new(contract: contracts(:one), payroll_period: payroll_periods(:one))
    assert_not novelty.valid?
    assert_equal [ :amount, :kind ], novelty.errors.attribute_names.sort
  end
end
