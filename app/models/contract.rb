class Contract < ApplicationRecord
  INDEFINITE_SALARY_FLOOR = 400_000

  belongs_to :employee
  has_many :payroll_novelties, dependent: :destroy
  has_many :payslips, dependent: :restrict_with_error

  enum :contract_type, { indefinido: "indefinido", plazo_fijo: "plazo_fijo", obra: "obra" }, validate: true

  validates :base_salary, numericality: { only_integer: true, greater_than: 0 }
  validates :start_date, presence: true
  validate :end_date_after_start_date
  validate :check_indefinite_salary

  scope :active, -> { where(end_date: nil).or(where(end_date: Date.current..)) }

  def active_in?(period)
    start_date <= period.dates.end && (end_date.nil? || end_date >= period.dates.begin)
  end

  # Un sueldo vacío lo informa la validación numericality.
  def check_indefinite_salary
    return unless indefinido? && base_salary
    return if base_salary > INDEFINITE_SALARY_FLOOR

    errors.add(:base_salary, "debe ser mayor a $400.000 en un contrato indefinido")
  end

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank? || end_date >= start_date
    errors.add(:end_date, "debe ser posterior a la fecha de inicio")
  end
end