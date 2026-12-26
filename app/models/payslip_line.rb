class PayslipLine < ApplicationRecord
  belongs_to :payslip

  enum :category, {
    taxable_income: "taxable_income",       # haber imponible
    non_taxable_income: "non_taxable_income", # haber no imponible
    legal_deduction: "legal_deduction",     # AFP, salud, cesantía, impuesto
    other_deduction: "other_deduction"
  }

  validates :code, :description, presence: true
  validates :amount, numericality: { only_integer: true }
end