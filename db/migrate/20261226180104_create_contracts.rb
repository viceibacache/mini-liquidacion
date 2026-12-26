class CreateContracts < ActiveRecord::Migration[8.1]
  def change
    create_table :contracts do |t|
      t.references :employee, null: false, foreign_key: true
      t.string :contract_type
      t.bigint :base_salary
      t.date :start_date
      t.date :end_date

      t.timestamps
    end
  end
end
