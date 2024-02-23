class CreateLotteries < ActiveRecord::Migration[7.1]
  def change
    create_table :lotteries, id: :uuid do |t|
      t.references :show, null: false, foreign_key: true, type: :uuid
      t.datetime :show_time, null: false
      t.integer :price_per_ticket, null: false
      t.integer :ticket_limit, null: false

      t.timestamps

      t.index [:show_time, :show_id], unique: true
    end
  end
end
