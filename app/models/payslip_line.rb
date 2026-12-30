class PayslipLine < ApplicationRecord
  belongs_to :payslip

  enum :category, {
    taxable_income: "taxable_income",
    non_taxable_income: "non_taxable_income",
    legal_deduction: "legal_deduction",
    other_deduction: "other_deduction"
  }, validate: true

  validates :code, :description, presence: true
  validates :amount, numericality: { only_integer: true }
end