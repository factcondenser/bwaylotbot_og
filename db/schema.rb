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

ActiveRecord::Schema[8.0].define(version: 2025_04_17_063754) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "lotteries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "show_id", null: false
    t.datetime "show_time", null: false
    t.datetime "created_at", null: false
    t.index ["show_id"], name: "index_lotteries_on_show_id"
    t.index ["show_time", "show_id"], name: "index_lotteries_on_show_time_and_show_id", unique: true
  end

  create_table "lottery_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "lottery_id", null: false
    t.uuid "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lottery_id", "user_id"], name: "index_lottery_entries_on_lottery_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_lottery_entries_on_user_id"
  end

  create_table "lottery_infos", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "lottery_id", null: false
    t.integer "price_per_ticket_cents", default: 0, null: false
    t.string "price_per_ticket_currency", default: "USD", null: false
    t.integer "ticket_limit", null: false
    t.integer "status", null: false
    t.datetime "opens_at"
    t.datetime "closes_at"
    t.datetime "discarded_at"
    t.datetime "created_at", null: false
    t.index ["discarded_at"], name: "index_lottery_infos_on_discarded_at"
    t.index ["lottery_id", "discarded_at"], name: "index_lottery_infos_on_lottery_id_and_discarded_at"
  end

  create_table "lucky_seat_accounts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "email", null: false
    t.string "password", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_lucky_seat_accounts_on_email", unique: true
    t.index ["user_id"], name: "index_lucky_seat_accounts_on_user_id", unique: true
  end

  create_table "show_selections", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "show_id", null: false
    t.uuid "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["show_id", "user_id"], name: "index_show_selections_on_show_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_show_selections_on_user_id"
  end

  create_table "shows", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "path"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "discarded_at"
    t.integer "provider", limit: 2, null: false
    t.index ["code"], name: "index_shows_on_code", unique: true
    t.index ["discarded_at"], name: "index_shows_on_discarded_at"
    t.index ["provider"], name: "index_shows_on_provider"
  end

  create_table "telecharge_accounts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "email", null: false
    t.string "password", null: false
    t.integer "provider", limit: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email", "provider"], name: "index_telecharge_accounts_on_email_and_provider", unique: true
    t.index ["user_id"], name: "index_telecharge_accounts_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.date "date_of_birth", null: false
    t.string "zip_code", limit: 6, null: false
    t.string "password_digest", null: false
    t.string "confirm_token"
    t.datetime "confirm_token_generated_at"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_reset_token"
    t.datetime "password_reset_token_generated_at"
    t.index ["confirm_token"], name: "index_users_on_confirm_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["password_reset_token"], name: "index_users_on_password_reset_token", unique: true
  end

  add_foreign_key "lotteries", "shows"
  add_foreign_key "lottery_entries", "lotteries"
  add_foreign_key "lottery_entries", "users"
  add_foreign_key "lottery_infos", "lotteries"
  add_foreign_key "lucky_seat_accounts", "users"
  add_foreign_key "show_selections", "shows"
  add_foreign_key "show_selections", "users"
  add_foreign_key "telecharge_accounts", "users"
end
