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

ActiveRecord::Schema[8.1].define(version: 2026_05_26_034123) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "ranked_game_participants", force: :cascade do |t|
    t.integer "champion_id"
    t.datetime "created_at", null: false
    t.string "nickname"
    t.string "puuid"
    t.integer "ranked_game_id", null: false
    t.string "riot_id"
    t.integer "spell1_id"
    t.integer "spell2_id"
    t.integer "team_id"
    t.datetime "updated_at", null: false
    t.index ["ranked_game_id"], name: "index_ranked_game_participants_on_ranked_game_id"
  end

  create_table "ranked_games", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "game_id"
    t.integer "game_length"
    t.bigint "game_start_time"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "ranked_game_participants", "ranked_games"
end
