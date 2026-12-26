class Employee < ApplicationRecord
  has_many :contracts, dependent: :restrict_with_error
  has_many :payslips, through: :contracts

  validates :rut, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true

  def current_contract
    contracts.active.order(start_date: :desc).first
  end
end