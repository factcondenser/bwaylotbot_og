class User < ApplicationRecord
  ADMIN_EMAILS = %w[
    markpan@live.com
  ].freeze
  CONFIRM_PERIOD = 2.days
  PASSWORD_RESET_PERIOD = 1.hour

  has_many :lottery_entries, dependent: :destroy
  has_many :lotteries, through: :lottery_entries
  has_many :show_selections, dependent: :destroy
  has_many :shows, through: :show_selections
  has_many :telecharge_accounts, dependent: :destroy
  has_one :lucky_seat_account, dependent: :destroy

  has_secure_password

  validates :confirm_token, uniqueness: true, allow_blank: true
  validates :email, uniqueness: true, format: VALID_EMAIL_REGEX
  validates :first_name, :last_name, :date_of_birth, presence: true
  validates :password_reset_token, uniqueness: true, allow_blank: true
  validates :zip_code, length: {minimum: 5, maximum: 6}

  scope :admin, -> { where(email: ADMIN_EMAILS) }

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

  def password_reset_token_expired?
    password_reset_token_generated_at < PASSWORD_RESET_PERIOD.ago
  end

  def send_password_reset_email!
    generate_password_reset_token!
    UserMailer.with(user: self).password_reset.deliver
  end

  def dob_day = date_of_birth.strftime('%d')
  def dob_month = date_of_birth.strftime('%m')
  def dob_year = date_of_birth.strftime('%Y')

  def should_enter_lotteries_for_lucky_seat?
    lucky_seat_account.present? && Show.lucky_seat.any? { |show| should_enter_lotteries_for_show?(show:) }
  end

  def should_enter_lotteries_for_telecharge?
    telecharge_account.present? && Show.telecharge.any? { |show| should_enter_lotteries_for_show?(show:) }
  end

  def should_enter_lotteries_for_show?(show:)
    return false if shows.exclude?(show)

    unentered_open_lotteries_for_show(show:).any?
  end

  def unentered_open_lotteries_for_show(show:)
    show.lotteries.open - lotteries.public_send(show.code)
  end

  private

  def generate_confirm_token!
    update!(confirm_token: SecureRandom.uuid, confirm_token_generated_at: Time.current)
  end

  def generate_password_reset_token!
    update!(password_reset_token: SecureRandom.uuid, password_reset_token_generated_at: Time.current)
  end
end
