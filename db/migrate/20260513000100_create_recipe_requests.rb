# ABOUTME: Creates recipe request records from the user's cooking brief.
# ABOUTME: Stores ingredients, constraints, mood, skill, tools, and notes.
class CreateRecipeRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :recipe_requests do |t|
      t.text :ingredients, null: false
      t.integer :servings, null: false
      t.string :time_limit, null: false
      t.string :mood, null: false
      t.string :skill_level, null: false
      t.json :tools, null: false, default: []
      t.string :avoid_ingredients, null: false, default: ""
      t.text :notes, null: false, default: ""

      t.timestamps
    end
  end
end
