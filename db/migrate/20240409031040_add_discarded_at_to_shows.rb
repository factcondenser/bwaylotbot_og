class AddDiscardedAtToShows < ActiveRecord::Migration[7.2]
  def change
    add_column :shows, :discarded_at, :datetime
    add_index :shows, :discarded_at
  end
end
