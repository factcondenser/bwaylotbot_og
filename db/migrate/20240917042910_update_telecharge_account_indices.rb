class UpdateTelechargeAccountIndices < ActiveRecord::Migration[7.2]
  def change
    remove_index :telecharge_accounts, :user_id, unique: true

    change_table(:telecharge_accounts) do |t|
      t.index [:email, :provider], unique: true
      t.index :user_id
    end

    remove_index :telecharge_accounts, :email, unique: true
  end
end
