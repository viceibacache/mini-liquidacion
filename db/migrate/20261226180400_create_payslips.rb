class CreatePayslips < ActiveRecord::Migration[8.1]
  def change
    create_table :payslips do |t|
      t.references :contract, null: false, foreign_key: true
      t.references :payroll_period, null: false, foreign_key: true
      t.bigint :taxable_total, null: false
      t.bigint :net_total, null: false

      t.timestamps
    end
    add_index :payslips, [ :contract_id, :payroll_period_id ], unique: true
  end
end
