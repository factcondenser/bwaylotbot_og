class CreateLotteryEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :lottery_entries do |t|
      t.references :lottery, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true

      t.timestamps

      t.index [:lottery_id, :user_id], unique: true
    end
  end
end
