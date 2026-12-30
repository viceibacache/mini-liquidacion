class PayrollNovelty < ApplicationRecord
  belongs_to :contract
  belongs_to :payroll_period

  validates :kind, presence: true
  validates :amount, numericality: { only_integer: true }

  scope :recent_first, -> {
    eager_load(:payroll_period).order("payroll_periods.year DESC, payroll_periods.month DESC, payroll_novelties.id")
  }
end
