class Lottery < ApplicationRecord
  include Immutable

  belongs_to :show
  has_many :lottery_infos, dependent: :destroy
  has_many :lottery_entries, dependent: :destroy
  has_many :users, through: :lottery_entries

  # See https://edgeapi.rubyonrails.org/classes/ActiveRecord/Relation.html#method-i-create_or_find_by
  # for why this uniqueness validation must be commented out.
  # validates :show, uniqueness: { scope: :show_time }
  validates :show_time, presence: true

  default_scope { where(show_time: Time.current..) }
  scope :closed, -> { closed_as_of(Time.current) }
  scope :closed_as_of, ->(time) { joins(:lottery_infos).merge(LotteryInfo.kept.closed_as_of(time)) }
  scope :open, -> { open_as_of(Time.current) }
  scope :open_as_of, ->(time) { joins(:lottery_infos).merge(LotteryInfo.kept.open_as_of(time)) }
  scope :upcoming, -> { upcoming_as_of(Time.current) }
  scope :upcoming_as_of, ->(time) { joins(:lottery_infos).merge(LotteryInfo.kept.upcoming_as_of(time)) }

  delegate :code, :name, to: :show, prefix: true
  delegate :status, :closes_at, :opens_at, :price_per_ticket, :ticket_limit,
           to: :lottery_info, allow_nil: true

  def info
    {
      show_name:,
      show_time: pretty_time(show_time),
      status:,
      closes_at: pretty_time(closes_at),
      opens_at: pretty_time(opens_at),
      price_per_ticket: price_per_ticket.format,
      ticket_limit:
    }.compact
  end

  def closed?
    lottery_infos.kept.closed_as_of(Time.current).exists?
  end

  def open?
    lottery_infos.kept.open_as_of(Time.current).exists?
  end

  def upcoming?
    lottery_infos.kept.upcoming_as_of(Time.current).exists?
  end

  private

  def lottery_info
    lottery_infos.kept.first
  end

  def pretty_time(time)
    return unless time

    time.in_time_zone(Constants::EASTERN_TIME_ZONE).strftime('%a %b %e %Y at %l:%M %P ET').squish
  end
end
