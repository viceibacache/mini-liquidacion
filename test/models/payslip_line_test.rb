require "test_helper"

class PayslipLineTest < ActiveSupport::TestCase
  test "requiere una categoría válida" do
    line = payslip_lines(:one)
    [ nil, "otra" ].each do |category|
      line.category = category
      assert_not line.valid?
      assert line.errors.key?(:category)
    end
  end
end
