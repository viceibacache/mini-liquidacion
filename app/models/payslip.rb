class Payslip < ApplicationRecord
  belongs_to :contract
  belongs_to :payroll_period
  has_many :lines, class_name: "PayslipLine", dependent: :destroy
  has_one :employee, through: :contract
end