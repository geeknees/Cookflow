# ABOUTME: Creates cooking sessions for following and completing a generated recipe.
# ABOUTME: Stores completion status, rating, memo, and cooked timestamp.
class CreateCookingSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :cooking_sessions do |t|
      t.references :generated_recipe, null: false, foreign_key: true
      t.string :status, null: false, default: "active"
      t.string :rating
      t.text :memo, null: false, default: ""
      t.datetime :cooked_at

      t.timestamps
    end

    add_index :cooking_sessions, :status
    add_index :cooking_sessions, :rating
  end
end
