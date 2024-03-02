class CreateLotteries < ActiveRecord::Migration[7.1]
  def change
    create_table :lotteries, id: :uuid do |t|
      t.references :show, null: false, foreign_key: true, type: :uuid
      t.datetime :show_time, null: false

      t.datetime :created_at, null: false

      t.index [:show_time, :show_id], unique: true
    end
  end
end
