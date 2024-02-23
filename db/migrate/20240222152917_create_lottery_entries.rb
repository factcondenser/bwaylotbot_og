class CreateLotteryEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :lottery_entries, id: :uuid do |t|
      t.references :lottery, null: false, foreign_key: true, type: :uuid, index: false
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps

      t.index [:lottery_id, :user_id], unique: true
    end
  end
end
