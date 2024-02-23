class CreateShowSelections < ActiveRecord::Migration[7.1]
  def change
    create_table :show_selections, id: :uuid do |t|
      t.references :show, null: false, foreign_key: true, type: :uuid, index: false
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps

      t.index [:show_id, :user_id], unique: true
    end
  end
end
