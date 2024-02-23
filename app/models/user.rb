class User < ApplicationRecord
  ADMIN_EMAILS = %w[
    markpan@hey.com
  ].freeze

  has_secure_password

  has_many :lottery_entries, dependent: :destroy
  has_many :lotteries, through: :lottery_entries
  has_many :show_selections, dependent: :destroy
  has_many :shows, through: :show_selections
  has_one :lucky_seat_password, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true

  alias confirmed? confirmed_at?

  def admin?
    ADMIN_EMAILS.include?(email)
  end

  def confirm!
    update!(confirm_token: nil, confirm_token_generated_at: nil, confirmed_at: Time.current)
  end

  def generate_confirm_token!
    update!(confirm_token: SecureRandom.uuid, confirm_token_generated_at: Time.current)
  end
end
