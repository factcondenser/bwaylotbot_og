class CreateShows < ActiveRecord::Migration[7.1]
  def change
    create_table :shows, id: :uuid do |t|
      t.string :code, null: false, index: { unique: true }
      t.string :name, null: false, index: { unique: true }
      t.string :path, null: false, index: { unique: true }

      t.timestamps
    end
  end
end
