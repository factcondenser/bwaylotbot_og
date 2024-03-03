class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users, id: :uuid do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.date :date_of_birth, null: false
      t.string :zip_code, null: false, limit: 6
      t.string :password_digest, null: false
      t.string :confirm_token, index: { unique: true }
      t.datetime :confirm_token_generated_at
      t.datetime :confirmed_at

      t.timestamps
    end
  end
end
