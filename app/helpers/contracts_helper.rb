module ContractsHelper
  CONTRACT_TYPE_LABELS = {
    "indefinido" => "Indefinido",
    "plazo_fijo" => "Plazo fijo",
    "obra" => "Por obra"
  }.freeze

  def contract_type_label(type)
    CONTRACT_TYPE_LABELS.fetch(type)
  end

  def contract_type_options
    Contract.contract_types.keys.map { |type| [ contract_type_label(type), type ] }
  end
end
