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

ActiveRecord::Schema[7.1].define(version: 2024_02_22_152917) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "lotteries", force: :cascade do |t|
    t.bigint "show_id", null: false
    t.time "show_time", null: false
    t.integer "price_per_ticket", null: false
    t.integer "ticket_limit", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["show_id"], name: "index_lotteries_on_show_id"
    t.index ["show_time", "show_id"], name: "index_lotteries_on_show_time_and_show_id", unique: true
  end

  create_table "lottery_entries", force: :cascade do |t|
    t.bigint "lottery_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lottery_id", "user_id"], name: "index_lottery_entries_on_lottery_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_lottery_entries_on_user_id"
  end

  create_table "lucky_seat_passwords", force: :cascade do |t|
    t.string "password_digest"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_lucky_seat_passwords_on_user_id", unique: true
  end

  create_table "shows", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_shows_on_code", unique: true
    t.index ["name"], name: "index_shows_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "password_digest", null: false
    t.string "password_confirmation", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "lotteries", "shows"
  add_foreign_key "lottery_entries", "lotteries"
  add_foreign_key "lottery_entries", "users"
  add_foreign_key "lucky_seat_passwords", "users"
end
