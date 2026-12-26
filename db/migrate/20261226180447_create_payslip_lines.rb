class CreatePayslipLines < ActiveRecord::Migration[8.1]
  def change
    create_table :payslip_lines do |t|
      t.references :payslip, null: false, foreign_key: true
      t.string :category
      t.string :code
      t.string :description
      t.bigint :amount

      t.timestamps
    end
  end
end
