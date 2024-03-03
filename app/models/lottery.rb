class Lottery < ApplicationRecord
  include Immutable

  belongs_to :show
  has_many :lottery_infos, -> { order(created_at: :desc) }, dependent: :destroy, inverse_of: :lottery
  has_many :lottery_entries, dependent: :destroy
  has_many :users, through: :lottery_entries

  # See https://edgeapi.rubyonrails.org/classes/ActiveRecord/Relation.html#method-i-create_or_find_by
  # for why this uniqueness validation must be commented out.
  # validates :show, uniqueness: { scope: :show_time }
  validates :show_time, presence: true

  default_scope { where(show_time: Time.current..) }
  scope :open_as_of, ->(time) { joins(:lottery_infos).merge(LotteryInfo.open_as_of(time)).distinct }

  delegate :status, :closed?, :open?, :upcoming?, :closes_at, :opens_at,
           :price_per_ticket, :ticket_limit, to: :lottery_info, allow_nil: true

  def lottery_info
    lottery_infos.first
  end
end
