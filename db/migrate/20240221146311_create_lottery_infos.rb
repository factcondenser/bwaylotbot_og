class CreateLotteryInfos < ActiveRecord::Migration[7.1]
  def change
    create_table :lottery_infos, id: :uuid do |t|
      t.references :lottery, null: false, foreign_key: true, type: :uuid
      t.monetize :price_per_ticket, null: false
      t.integer :ticket_limit, null: false
      t.integer :status, null: false
      t.datetime :opens_at
      t.datetime :closes_at

      t.datetime :created_at, null: false, index: true
    end
  end
end
