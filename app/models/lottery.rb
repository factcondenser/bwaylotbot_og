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
  scope :broadway_direct, -> { joins(:show).merge(Show.broadway_direct) }
  scope :lucky_seat, -> { joins(:show).merge(Show.lucky_seat) }
  scope :telecharge, -> { joins(:show).merge(Show.telecharge) }

  delegate :code, :name, to: :show, prefix: true
  delegate :status, :closes_at, :opens_at, :price_per_ticket, :ticket_limit,
           to: :lottery_info, allow_nil: true

  class << self
    Show.pluck(:code).each do |code|
      raise ShowCodeError, "Defining `Lottery.#{code}` would override existing class method." if Lottery.respond_to?(code)

      define_method(code) do
        joins(:show).where(show: {code:})
      end
    end
  end

  def track!(lottery_info:)
    return unless will_be_changed_by?(lottery_info:)

    ApplicationRecord.transaction do
      self.lottery_info&.discard!
      lottery_infos << lottery_info
    end
  end

  def show_time_pretty = pretty_time(show_time)
  def closes_at_pretty = pretty_time(closes_at)
  def opens_at_pretty = pretty_time(opens_at)

  def info
    {
      show_name:,
      show_time: show_time_pretty,
      status:,
      closes_at: closes_at_pretty,
      opens_at: opens_at_pretty,
      price_per_ticket: price_per_ticket.format,
      ticket_limit:,
    }.compact
  end

  def lottery_info
    lottery_infos.kept.first
  end

  def closed? = lottery_infos.kept.closed_as_of(Time.current).exists?
  def open? = lottery_infos.kept.open_as_of(Time.current).exists?
  def upcoming? = lottery_infos.kept.upcoming_as_of(Time.current).exists?

  private

  def will_be_changed_by?(lottery_info:)
    (status != lottery_info.status) ||
      (opens_at != lottery_info.opens_at) ||
      (closes_at != lottery_info.closes_at) ||
      (ticket_limit != lottery_info.ticket_limit) ||
      (price_per_ticket != lottery_info.price_per_ticket)
  end

  def pretty_time(time)
    return unless time

    time.in_time_zone(Constants::EASTERN_TIME_ZONE).strftime('%a %b %e %Y at %l:%M %P ET').squish
  end
end
