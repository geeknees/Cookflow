# ABOUTME: Creates chat messages exchanged during an active cooking session.
# ABOUTME: Stores user questions and assistant adjustment advice.
class CreateCookingMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :cooking_messages do |t|
      t.references :cooking_session, null: false, foreign_key: true
      t.string :role, null: false
      t.text :content, null: false
      t.json :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :cooking_messages, :role
  end
end
