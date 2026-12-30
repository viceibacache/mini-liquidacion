class PayrollPeriod < ApplicationRecord
  has_many :payslips, dependent: :restrict_with_error
  has_many :payroll_novelties, dependent: :destroy

  enum :status, { open: "open", calculated: "calculated", closed: "closed" }, default: :open, validate: true

  validates :year, presence: true
  validates :month, inclusion: { in: 1..12 }
  validates :month, uniqueness: { scope: :year }

  def dates
    Date.new(year, month).all_month
  end
end