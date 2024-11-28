class Show < ApplicationRecord
  include Discard::Model

  CODE_TO_DISPLAY_NAME = {
    mama_im_a_big_girl_now: "Mama, I'm a Big Girl Now!",
  }.freeze

  has_many :lotteries, dependent: :destroy
  has_many :show_selections, dependent: :destroy
  has_many :users, through: :show_selections

  validates :code, :name, presence: true, uniqueness: true
  validate :code_is_not_existing_class_method

  enum :provider, {broadway_direct: 0, lucky_seat: 1, telecharge: 2}

  default_scope { kept }
  scope :broadway_direct, -> { where(provider: providers.fetch(:broadway_direct)) }
  scope :lucky_seat, -> { where(provider: providers.fetch(:lucky_seat)) }
  scope :telecharge, -> { where(provider: providers.fetch(:telecharge)) }

  class << self
    Show.pluck(:code).each do |code|
      raise ShowCodeError, "Defining `Show.#{code}` would override existing class method." if Show.respond_to?(code)

      define_method(code) do
        find_by(code:)
      end
    end
  end

  def display_name
    CODE_TO_DISPLAY_NAME[code.to_sym] || name
  end

  private

  def code_is_not_existing_class_method
    return unless will_save_change_to_code? && Show.respond_to?(code)

    errors.add(:code, 'cannot be the name of an existing class method.')
  end
end
