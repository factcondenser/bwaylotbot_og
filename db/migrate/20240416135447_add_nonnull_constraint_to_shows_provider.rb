class AddNonnullConstraintToShowsProvider < ActiveRecord::Migration[7.2]
  def change
    change_column :shows, :provider, :integer, limit: 1, null: false
  end
end
