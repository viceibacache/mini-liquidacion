# Calcula y guarda la liquidación de un contrato en un período.
# Si ya existe una, la recalcula y reemplaza sus líneas.
#
#   CalculatePayslip.call(contract: contract, period: period)
class CalculatePayslip < ApplicationService
  TAX_RATE = BigDecimal("0.27")
  DAYS_IN_MONTH = 30 # Mes comercial: todo mes completo se paga como 30 días.
  NOVELTY_LINES = {
    "horas_extra" => { category: :taxable_income, description: "Horas extra" },
    "bono" => { category: :taxable_income, description: "Bono" },
    "descuento" => { category: :other_deduction, description: "Descuento" }
  }.freeze

  def initialize(contract:, period:)
    @contract = contract
    @period = period
  end

  def call
    # El bloqueo evita que el período se cierre, o se calcule en paralelo, a mitad del cálculo.
    @period.with_lock do
      errors = precondition_errors
      errors.any? ? failure(errors) : save_payslip
    end
  end

  private

  def precondition_errors
    errors = []
    errors << "El período está cerrado" if @period.closed?
    errors << "El contrato no está vigente en el período" unless @contract.active_in?(@period)

    unsupported = novelties.map(&:kind).uniq - NOVELTY_LINES.keys
    errors << "Novedades sin regla de cálculo: #{unsupported.join(", ")}" if unsupported.any?
    errors
  end

  def days_worked
    month = @period.dates
    first_day = @contract.start_date > month.begin ? [ @contract.start_date.day, DAYS_IN_MONTH ].min : 1
    ends_early = @contract.end_date && @contract.end_date < month.end
    last_day = ends_early ? @contract.end_date.day : DAYS_IN_MONTH

    last_day - first_day + 1
  end

  def novelties
    @novelties ||= @period.payroll_novelties.where(contract: @contract).order(:id).to_a
  end

  def save_payslip
    income, deductions = [ base_salary_line, *novelty_lines ].partition { |line| line[:category] == :taxable_income }
    taxable_total = total(income)
    tax = (taxable_total * TAX_RATE).round
    net_total = taxable_total - tax - total(deductions)
    return failure("Los descuentos superan el líquido a pagar") if net_total.negative?

    payslip = Payslip.find_or_initialize_by(contract: @contract, payroll_period: @period)
    payslip.lines.destroy_all
    payslip.lines.build([ *income, tax_line(tax), *deductions ])
    payslip.update!(taxable_total: taxable_total, net_total: net_total)

    success(payslip)
  end

  def total(lines)
    lines.sum { |line| line[:amount] }
  end

  def novelty_lines
    novelties.map { |novelty| { code: novelty.kind, amount: novelty.amount, **NOVELTY_LINES.fetch(novelty.kind) } }
  end

  def base_salary_line
    days = days_worked
    description = days == DAYS_IN_MONTH ? "Sueldo base" : "Sueldo base (#{days} días)"
    amount = (@contract.base_salary * Rational(days, DAYS_IN_MONTH)).round

    { category: :taxable_income, code: "sueldo_base", description: description, amount: amount }
  end

  # Los descuentos se guardan en positivo; la categoría indica que restan.
  def tax_line(amount)
    { category: :legal_deduction, code: "impuesto", description: "Impuesto", amount: amount }
  end
end
