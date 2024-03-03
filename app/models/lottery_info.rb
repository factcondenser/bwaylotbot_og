class LotteryInfo < ApplicationRecord
  include Immutable

  belongs_to :lottery

  validates :closes_at, presence: true, if: -> { open? }
  validates :opens_at, presence: true, if: -> { upcoming? }
  validates :ticket_limit, numericality: { only_integer: true, greater_than: 0 }

  monetize :price_per_ticket_cents, numericality: { greater_than_or_equal_to: 0 }

  enum :status, {
    closed: 0,
    open: 1,
    upcoming: 2
  }, validate: true

  scope :open_as_of, ->(time) { open.where(closes_at: time..).or(upcoming.where(opens_at: ...time)) }
end
