# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_26_180447) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "contracts", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.string "contract_type", null: false
    t.bigint "base_salary", null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_contracts_on_employee_id"
  end

  create_table "employees", force: :cascade do |t|
    t.string "rut", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["rut"], name: "index_employees_on_rut", unique: true
  end

  create_table "payroll_novelties", force: :cascade do |t|
    t.bigint "contract_id", null: false
    t.bigint "payroll_period_id", null: false
    t.string "kind", null: false
    t.bigint "amount", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_id"], name: "index_payroll_novelties_on_contract_id"
    t.index ["payroll_period_id"], name: "index_payroll_novelties_on_payroll_period_id"
  end

  create_table "payroll_periods", force: :cascade do |t|
    t.integer "year", null: false
    t.integer "month", null: false
    t.string "status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["year", "month"], name: "index_payroll_periods_on_year_and_month", unique: true
  end

  create_table "payslip_lines", force: :cascade do |t|
    t.bigint "payslip_id", null: false
    t.string "category", null: false
    t.string "code", null: false
    t.string "description", null: false
    t.bigint "amount", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["payslip_id"], name: "index_payslip_lines_on_payslip_id"
  end

  create_table "payslips", force: :cascade do |t|
    t.bigint "contract_id", null: false
    t.bigint "payroll_period_id", null: false
    t.bigint "taxable_total", null: false
    t.bigint "net_total", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contract_id", "payroll_period_id"], name: "index_payslips_on_contract_id_and_payroll_period_id", unique: true
    t.index ["contract_id"], name: "index_payslips_on_contract_id"
    t.index ["payroll_period_id"], name: "index_payslips_on_payroll_period_id"
  end

  add_foreign_key "contracts", "employees"
  add_foreign_key "payroll_novelties", "contracts"
  add_foreign_key "payroll_novelties", "payroll_periods"
  add_foreign_key "payslip_lines", "payslips"
  add_foreign_key "payslips", "contracts"
  add_foreign_key "payslips", "payroll_periods"
end
