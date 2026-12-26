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

ActiveRecord::Schema[8.1].define(version: 2026_12_26_060000) do
  create_table "coupons", force: :cascade do |t|
    t.string "code", null: false
    t.string "discount_type", null: false
    t.decimal "discount_value", precision: 10, scale: 2, null: false
    t.integer "usage_limit"
    t.integer "used_count", default: 0, null: false
    t.datetime "starts_at"
    t.datetime "expires_at"
    t.boolean "active", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_coupons_on_active"
    t.index ["code"], name: "index_coupons_on_code", unique: true
  end

  create_table "fortune_readings", force: :cascade do |t|
    t.integer "member_id", null: false
    t.date "reading_date", null: false
    t.string "reading_type", null: false
    t.text "result"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["member_id", "reading_date", "reading_type"], name: "index_fortune_readings_unique", unique: true
    t.index ["member_id"], name: "index_fortune_readings_on_member_id"
  end

  create_table "members", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "provider"
    t.string "uid"
    t.text "line_profile"
    t.date "birth_date"
    t.time "birth_time"
    t.string "birth_place"
    t.string "phone_number"
    t.decimal "latitude", precision: 10, scale: 8
    t.decimal "longitude", precision: 11, scale: 8
    t.integer "credits", default: 0, null: false
    t.index ["credits"], name: "index_members_on_credits"
    t.index ["email"], name: "index_members_on_email", unique: true
    t.index ["provider", "uid"], name: "index_members_on_provider_and_uid", unique: true
  end

  create_table "packages", force: :cascade do |t|
    t.string "name", null: false
    t.integer "credits", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.text "description"
    t.boolean "active", default: true
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_packages_on_active"
    t.index ["position"], name: "index_packages_on_position"
  end

  create_table "transactions", force: :cascade do |t|
    t.integer "member_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "status", default: "pending", null: false
    t.string "payment_method", default: "promptpay"
    t.text "promptpay_qr_data"
    t.string "reference_number", null: false
    t.integer "credits", default: 0
    t.datetime "paid_at"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "package_id"
    t.index ["member_id", "status"], name: "index_transactions_on_member_id_and_status"
    t.index ["member_id"], name: "index_transactions_on_member_id"
    t.index ["package_id"], name: "index_transactions_on_package_id"
    t.index ["reference_number"], name: "index_transactions_on_reference_number", unique: true
    t.index ["status"], name: "index_transactions_on_status"
  end

  add_foreign_key "fortune_readings", "members"
  add_foreign_key "transactions", "members"
  add_foreign_key "transactions", "packages"
end
