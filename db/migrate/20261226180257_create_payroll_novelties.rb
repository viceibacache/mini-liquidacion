class CreatePayrollNovelties < ActiveRecord::Migration[8.1]
  def change
    create_table :payroll_novelties do |t|
      t.references :contract, null: false, foreign_key: true
      t.references :payroll_period, null: false, foreign_key: true
      t.string :kind, null: false
      t.bigint :amount, null: false

      t.timestamps
    end
  end
end
