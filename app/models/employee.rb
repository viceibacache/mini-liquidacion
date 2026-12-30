class Employee < ApplicationRecord
  has_many :contracts, dependent: :restrict_with_error, before_add: :check_indefinite_contract_salary
  has_many :payslips, through: :contracts

  validates :rut, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true

  def current_contract
    contracts.active.order(start_date: :desc).first
  end

  private

  # Contract valida la misma regla al guardar; esto evita además que entre a la colección.
  def check_indefinite_contract_salary(contract)
    contract.check_indefinite_salary
    throw :abort if contract.errors.include?(:base_salary)
  end
end
