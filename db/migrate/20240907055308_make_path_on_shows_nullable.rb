class MakePathOnShowsNullable < ActiveRecord::Migration[7.2]
  def change
    change_column_null :shows, :path, true
  end
end
