# Ingreso de una novedad (horas extra, bono o descuento) para un contrato en un período.
# Las horas extra se ingresan en horas y se guardan en pesos; bonos y descuentos, directamente en pesos.
#
#   form = PayrollNoveltyForm.new(contract: contract, payroll_period_id: 1, kind: "horas_extra", hours: "10")
#   form.save ? form.novelty : form.errors
class PayrollNoveltyForm
  include ActiveModel::Model

  KINDS = { "horas_extra" => "Horas extra", "bono" => "Bono", "descuento" => "Descuento" }.freeze
  WEEKLY_HOURS = 42
  OVERTIME_SURCHARGE = Rational(3, 2)

  # hours y amount quedan tal como se ingresaron: convertirlos antes de validar
  # transformaría "50.000" en 50.
  attr_accessor :contract, :payroll_period_id, :kind, :hours, :amount
  attr_reader :novelty

  validates :contract, :payroll_period, presence: true
  validates :kind, inclusion: { in: KINDS.keys }
  validates :hours, numericality: { greater_than: 0 }, if: :overtime?
  validates :amount, numericality: { only_integer: true, greater_than: 0 }, unless: :overtime?
  validate :period_open, :contract_active_in_period

  # Permite usar form_with y params como si fuera un PayrollNovelty.
  def self.model_name
    ActiveModel::Name.new(self, nil, "PayrollNovelty")
  end

  def payroll_period
    PayrollPeriod.find_by(id: payroll_period_id)
  end

  def overtime?
    kind == "horas_extra"
  end

  def save
    return false unless valid?

    @novelty = PayrollNovelty.create!(
      contract: contract, payroll_period: payroll_period, kind: kind, amount: overtime? ? overtime_amount : amount.to_i
    )
    true
  end

  private

  # Valor hora: sueldo diario (sueldo / 30) por los 28 días de 4 semanas, dividido por las horas de esas semanas.
  def overtime_amount
    hourly_rate = Rational(contract.base_salary * 28, 30 * 4 * WEEKLY_HOURS)
    (hourly_rate * OVERTIME_SURCHARGE * hours.to_s.to_r).round
  end

  def period_open
    errors.add(:payroll_period, "está cerrado") if payroll_period&.closed?
  end

  def contract_active_in_period
    return if contract.nil? || payroll_period.nil? || contract.active_in?(payroll_period)

    errors.add(:contract, "no está vigente en el período")
  end
end
