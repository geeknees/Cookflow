# ABOUTME: Creates generated recipe candidate records backed by validated AI JSON.
# ABOUTME: Stores display fields, process details, safety notes, and save state.
class CreateGeneratedRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :generated_recipes do |t|
      t.references :recipe_request, null: false, foreign_key: true
      t.integer :candidate_index, null: false
      t.string :title, null: false
      t.text :summary, null: false
      t.integer :time_minutes, null: false
      t.string :difficulty, null: false
      t.json :used_ingredients, null: false, default: []
      t.json :missing_ingredients, null: false, default: []
      t.json :ingredients, null: false, default: []
      t.json :steps, null: false, default: []
      t.json :substitutions, null: false, default: []
      t.json :tips, null: false, default: []
      t.json :warnings, null: false, default: []
      t.json :source_payload, null: false, default: {}
      t.datetime :saved_at

      t.timestamps
    end

    add_index :generated_recipes, %i[recipe_request_id candidate_index], unique: true
  end
end
