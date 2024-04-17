class RemoveIndexesFromShows < ActiveRecord::Migration[7.2]
  def change
    remove_index :shows, :name
    remove_index :shows, :path
  end
end
