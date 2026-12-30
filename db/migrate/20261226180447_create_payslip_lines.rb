class CreatePayslipLines < ActiveRecord::Migration[8.1]
  def change
    create_table :payslip_lines do |t|
      t.references :payslip, null: false, foreign_key: true
      t.string :category, null: false
      t.string :code, null: false
      t.string :description, null: false
      t.bigint :amount, null: false

      t.timestamps
    end
  end
end
