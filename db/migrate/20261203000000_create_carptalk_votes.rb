# frozen_string_literal: true

class CreateCarptalkVotes < ActiveRecord::Migration[7.1]
  def change
    create_table :carptalk_votes do |t|
      t.references :topic, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.integer :value, null: false
      t.timestamps
    end
    add_index :carptalk_votes, %i[topic_id user_id], unique: true
    add_index :carptalk_votes, :updated_at
    add_check_constraint :carptalk_votes, "value IN (-1, 1)", name: "carptalk_vote_direction"
    create_table :carptalk_vote_heat, id: false do |t|
      t.references :topic, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.float :heat, null: false
    end
  end
end
