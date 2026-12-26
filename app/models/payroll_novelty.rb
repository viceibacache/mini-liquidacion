class PayrollNovelty < ApplicationRecord
  belongs_to :contract
  belongs_to :payroll_period
end
