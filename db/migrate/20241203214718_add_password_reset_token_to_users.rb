class AddPasswordResetTokenToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :password_reset_token, :string
    add_column :users, :password_reset_token_generated_at, :datetime

    add_index :users, :password_reset_token, unique: true
  end
end
