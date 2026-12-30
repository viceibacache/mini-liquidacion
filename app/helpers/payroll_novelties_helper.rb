module PayrollNoveltiesHelper
  def novelty_kind_label(kind)
    PayrollNoveltyForm::KINDS.fetch(kind, kind)
  end

  def novelty_kind_options
    PayrollNoveltyForm::KINDS.invert.to_a
  end

  def period_label(period)
    format("%02d-%d", period.month, period.year)
  end
end
