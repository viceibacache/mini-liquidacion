class PayrollNovelty < ApplicationRecord
  belongs_to :contract
  belongs_to :payroll_period

  validates :kind, presence: true
  validates :amount, numericality: { only_integer: true }
end
