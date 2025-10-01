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

ActiveRecord::Schema[8.0].define(version: 2025_10_01_084953) do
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
    t.index ["email"], name: "index_members_on_email", unique: true
    t.index ["provider", "uid"], name: "index_members_on_provider_and_uid", unique: true
  end

  add_foreign_key "fortune_readings", "members"
end
