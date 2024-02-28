class User < ApplicationRecord
  ADMIN_EMAILS = %w[
    markpan@hey.com
  ].freeze
  CONFIRM_PERIOD = 2.days
  VALID_EMAIL_REGEX = /\A[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}\z/

  has_secure_password

  has_many :lottery_entries, dependent: :destroy
  has_many :lotteries, through: :lottery_entries
  has_many :show_selections, dependent: :destroy
  has_many :shows, through: :show_selections
  has_one :lucky_seat_password, dependent: :destroy

  validates :email, uniqueness: true, format: VALID_EMAIL_REGEX
  validates :first_name, :last_name, presence: true

  def admin?
    ADMIN_EMAILS.include?(email)
  end

  def confirmed? = confirmed_at?

  def confirm_token_expired?
    confirm_token_generated_at < CONFIRM_PERIOD.ago
  end

  def send_confirmation_email!
    return if confirmed?

    generate_confirm_token!
    UserMailer.with(user: self).confirmation.deliver
  end

  def confirm!
    update!(confirm_token: nil, confirm_token_generated_at: nil, confirmed_at: Time.current)
  end

  private

  def generate_confirm_token!
    update!(confirm_token: SecureRandom.uuid, confirm_token_generated_at: Time.current)
  end
end
