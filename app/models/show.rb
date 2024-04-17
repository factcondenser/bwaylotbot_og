class Show < ApplicationRecord
  include Discard::Model

  has_many :lotteries, dependent: :destroy
  has_many :show_selections, dependent: :destroy
  has_many :users, through: :show_selections

  validates :code, :name, :path, presence: true, uniqueness: true
  validate :code_is_not_existing_class_method

  enum :provider, {broadway_direct: 0, lucky_seat: 1}

  default_scope { kept }
  scope :broadway_direct, -> { where(code: LotteryBots::BroadwayDirect::SUPPORTED_SHOWS) }
  scope :lucky_seat, -> { where(code: LotteryBots::LuckySeat::SUPPORTED_SHOWS) }

  class << self
    Show.pluck(:code).each do |code|
      raise ShowCodeError, "Defining `Show.#{code}` would override existing class method." if Show.respond_to?(code)

      define_method(code) do
        find_by(code:)
      end
    end
  end

  private

  def code_is_not_existing_class_method
    return unless will_save_change_to_code? && Show.respond_to?(code)

    errors.add(:code, 'cannot be the name of an existing class method.')
  end
end
