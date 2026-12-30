class CreateContracts < ActiveRecord::Migration[8.1]
  def change
    create_table :contracts do |t|
      t.references :employee, null: false, foreign_key: true
      t.string :contract_type, null: false
      t.bigint :base_salary, null: false
      t.date :start_date, null: false
      t.date :end_date

      t.timestamps
    end
  end
end
