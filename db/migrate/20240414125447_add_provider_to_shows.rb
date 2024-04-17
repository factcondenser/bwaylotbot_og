class AddProviderToShows < ActiveRecord::Migration[7.2]
  def change
    add_column :shows, :provider, :integer, limit: 1
    add_index :shows, :provider
  end
end
