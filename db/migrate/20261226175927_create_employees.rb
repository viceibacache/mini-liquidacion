class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :rut
      t.string :first_name
      t.string :last_name

      t.timestamps
    end
    add_index :employees, :rut, unique: true
  end
end
