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

ActiveRecord::Schema[8.1].define(version: 2026_06_22_000000) do
  create_table "next_engine_accounts", force: :cascade do |t|
    t.text "access_token", null: false
    t.datetime "access_token_expires_at", null: false
    t.string "company_name"
    t.string "company_ne_id", null: false
    t.datetime "created_at", null: false
    t.datetime "last_authenticated_at", null: false
    t.string "pic_kana"
    t.string "pic_mail_address"
    t.string "pic_name"
    t.string "pic_ne_id"
    t.text "refresh_token", null: false
    t.datetime "refresh_token_expires_at", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.index ["company_ne_id", "uid"], name: "index_next_engine_accounts_on_company_ne_id_and_uid", unique: true
    t.index ["company_ne_id"], name: "index_next_engine_accounts_on_company_ne_id"
    t.index ["pic_ne_id"], name: "index_next_engine_accounts_on_pic_ne_id"
  end
end
