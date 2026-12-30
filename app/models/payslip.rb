class Payslip < ApplicationRecord
  belongs_to :contract
  belongs_to :payroll_period
  has_many :lines, class_name: "PayslipLine", dependent: :destroy
  has_one :employee, through: :contract

  validates :taxable_total, :net_total, numericality: { only_integer: true }
  validates :contract_id, uniqueness: { scope: :payroll_period_id, message: "ya tiene una liquidación en este período" }
end