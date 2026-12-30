# Trabajadores y sus contratos
[
  { rut: "12345678-5", first_name: "Aragorn", last_name: "Elessar",
    contract: { contract_type: "indefinido", base_salary: 1_200_000, start_date: Date.new(2025, 3, 1) } },
  { rut: "11111111-1", first_name: "Peregrin", last_name: "Took",
    contract: { contract_type: "plazo_fijo", base_salary: 850_000, start_date: Date.new(2026, 10, 1), end_date: Date.new(2027, 3, 31) } },
  { rut: "9876543-3", first_name: "Samwise", last_name: "Gamgee",
    contract: { contract_type: "obra", base_salary: 700_000, start_date: Date.new(2026, 11, 1) } },
  { rut: "1232345-K", first_name: "Bilbo", last_name: "Baggins",
      contract: { contract_type: "indefinido", base_salary: 1_000_000, start_date: Date.new(2025, 4, 1) } },
  { rut: "87654321-4", first_name: "Frodo", last_name: "Baggins",
      contract: { contract_type: "indefinido", base_salary: 600_000, start_date: Date.new(2025, 6, 1) } }
].each do |data|
  employee = Employee.find_or_create_by!(rut: data[:rut]) do |e|
    e.first_name = data[:first_name]
    e.last_name = data[:last_name]
  end
  contract = data[:contract]
  employee.contracts.find_or_create_by!(start_date: contract[:start_date]) do |c|
    c.assign_attributes(contract)
  end
end

# Contrato anterior de Bilbo: plazo fijo que luego pasó a indefinido
bilbo = Employee.find_by!(rut: "1232345-K")
bilbo.contracts.find_or_create_by!(start_date: Date.new(2024, 10, 1)) do |c|
  c.contract_type = "plazo_fijo"
  c.base_salary = 800_000
  c.end_date = Date.new(2025, 3, 31)
end

# Períodos
[
  { year: 2026, month: 11, status: "closed" },
  { year: 2026, month: 12, status: "open" }
].each do |data|
  PayrollPeriod.find_or_create_by!(year: data[:year], month: data[:month]) do |p|
    p.status = data[:status]
  end
end

puts "#{Employee.count} trabajadores, #{Contract.count} contratos, #{PayrollPeriod.count} períodos"
