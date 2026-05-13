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

ActiveRecord::Schema[8.1].define(version: 2026_05_13_000400) do
  create_table "cooking_messages", force: :cascade do |t|
    t.text "content", null: false
    t.integer "cooking_session_id", null: false
    t.datetime "created_at", null: false
    t.json "metadata", default: {}, null: false
    t.string "role", null: false
    t.datetime "updated_at", null: false
    t.index ["cooking_session_id"], name: "index_cooking_messages_on_cooking_session_id"
    t.index ["role"], name: "index_cooking_messages_on_role"
  end

  create_table "cooking_sessions", force: :cascade do |t|
    t.datetime "cooked_at"
    t.datetime "created_at", null: false
    t.integer "generated_recipe_id", null: false
    t.text "memo", default: "", null: false
    t.string "rating"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["generated_recipe_id"], name: "index_cooking_sessions_on_generated_recipe_id"
    t.index ["rating"], name: "index_cooking_sessions_on_rating"
    t.index ["status"], name: "index_cooking_sessions_on_status"
  end

  create_table "generated_recipes", force: :cascade do |t|
    t.integer "candidate_index", null: false
    t.datetime "created_at", null: false
    t.string "difficulty", null: false
    t.json "ingredients", default: [], null: false
    t.json "missing_ingredients", default: [], null: false
    t.integer "recipe_request_id", null: false
    t.datetime "saved_at"
    t.json "source_payload", default: {}, null: false
    t.json "steps", default: [], null: false
    t.json "substitutions", default: [], null: false
    t.text "summary", null: false
    t.integer "time_minutes", null: false
    t.json "tips", default: [], null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.json "used_ingredients", default: [], null: false
    t.json "warnings", default: [], null: false
    t.index ["recipe_request_id", "candidate_index"], name: "idx_on_recipe_request_id_candidate_index_4f852b9b15", unique: true
    t.index ["recipe_request_id"], name: "index_generated_recipes_on_recipe_request_id"
  end

  create_table "recipe_requests", force: :cascade do |t|
    t.string "avoid_ingredients", default: "", null: false
    t.datetime "created_at", null: false
    t.text "ingredients", null: false
    t.string "mood", null: false
    t.text "notes", default: "", null: false
    t.integer "servings", null: false
    t.string "skill_level", null: false
    t.string "time_limit", null: false
    t.json "tools", default: [], null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "cooking_messages", "cooking_sessions"
  add_foreign_key "cooking_sessions", "generated_recipes"
  add_foreign_key "generated_recipes", "recipe_requests"
end
