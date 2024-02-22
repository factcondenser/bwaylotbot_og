class Lottery < ApplicationRecord
  belongs_to :show

  has_many :lottery_entries, dependent: :destroy
  has_many :users, through: :lottery_entries

  validates :show, uniqueness: { scope: :show_time }
  validates :show_time, presence: true
  validates :price_per_ticket, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :ticket_limit, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
