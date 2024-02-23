class CreateLuckySeatPasswords < ActiveRecord::Migration[7.1]
  def change
    create_table :lucky_seat_passwords, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: {unique: true}
      t.string :password_digest, null: false

      t.timestamps
    end
  end
end
