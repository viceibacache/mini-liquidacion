class CreatePayrollPeriods < ActiveRecord::Migration[8.1]
  def change
    create_table :payroll_periods do |t|
      t.integer :year
      t.integer :month
      t.integer :status

      t.timestamps
    end
  end
end
