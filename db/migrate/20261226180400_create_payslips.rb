class CreatePayslips < ActiveRecord::Migration[8.1]
  def change
    create_table :payslips do |t|
      t.references :contract, null: false, foreign_key: true
      t.references :payroll_period, null: false, foreign_key: true
      t.bigint :taxable_total
      t.bigint :net_total

      t.timestamps
    end
  end
end
