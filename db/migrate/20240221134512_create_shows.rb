class CreateShows < ActiveRecord::Migration[7.1]
  def change
    create_table :shows do |t|
      t.string :code, index: { unique: true }
      t.string :name, index: { unique: true }

      t.timestamps
    end
  end
end
