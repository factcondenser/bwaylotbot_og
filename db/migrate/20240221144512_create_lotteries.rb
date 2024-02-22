class CreateLotteries < ActiveRecord::Migration[7.1]
  def change
    create_table :lotteries do |t|
      t.integer :show_name
      t.time :show_time
      t.integer :ticket_limit
      t.integer :price_per_ticket

      t.timestamps

      t.index [:show_time, :show_name], unique: true
    end
  end
end
