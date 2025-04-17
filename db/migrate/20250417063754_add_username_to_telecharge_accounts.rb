class AddUsernameToTelechargeAccounts < ActiveRecord::Migration[8.0]
  def change
    add_column :telecharge_accounts, :username, :string
  end
end
