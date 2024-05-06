class CreateTelechargeAccounts < ActiveRecord::Migration[7.2]
  def change
    create_table :telecharge_accounts, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: {unique: true}
      t.string :email, null: false, index: {unique: true}
      t.string :password, null: false
      t.integer :provider, limit: 1, null: false

      t.timestamps
    end
  end
end
