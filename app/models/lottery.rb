class Lottery < ApplicationRecord
  validates :show_name, uniqueness: { scope: :show_time }
  validates :show_name, :show_time, presence: true
  validates :price_per_ticket, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :ticket_limit, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
