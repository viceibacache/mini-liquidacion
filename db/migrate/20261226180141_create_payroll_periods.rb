class CreatePayrollPeriods < ActiveRecord::Migration[8.1]
  def change
    create_table :payroll_periods do |t|
      t.integer :year, null: false
      t.integer :month, null: false
      t.string :status, null: false, default: "open"

      t.timestamps
    end
    add_index :payroll_periods, [ :year, :month ], unique: true
  end
end
