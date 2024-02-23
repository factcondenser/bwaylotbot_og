class User < ApplicationRecord
  has_secure_password

  has_many :lottery_entries, dependent: :destroy
  has_many :lotteries, through: :lottery_entries
  has_many :show_selections, dependent: :destroy
  has_many :shows, through: :show_selections
  has_one :lucky_seat_password, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true
end
