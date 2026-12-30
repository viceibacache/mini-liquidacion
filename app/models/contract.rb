class Contract < ApplicationRecord
  belongs_to :employee
  has_many :payroll_novelties, dependent: :destroy
  has_many :payslips, dependent: :restrict_with_error

  enum :contract_type, { indefinido: "indefinido", plazo_fijo: "plazo_fijo", obra: "obra" }, validate: true

  validates :base_salary, numericality: { only_integer: true, greater_than: 0 }
  validates :start_date, presence: true
  validate :end_date_after_start_date

  scope :active, -> { where(end_date: nil).or(where(end_date: Date.current..)) }

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank? || end_date >= start_date
    errors.add(:end_date, "debe ser posterior a la fecha de inicio")
  end
end