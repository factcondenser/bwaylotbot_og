class CreateLotteries < ActiveRecord::Migration[7.1]
  def change
    create_table :lotteries do |t|
      t.integer :show_name, null: false
      t.time :show_time, null: false
      t.integer :price_per_ticket, null: false
      t.integer :ticket_limit, null: false

      t.timestamps

      t.index [:show_time, :show_name], unique: true
    end
  end
end
