class PasswordReset
  include ActiveModel::API

  validates :email, format: ApplicationRecord::VALID_EMAIL_REGEX

  attr_accessor :id, :email

  def send!
    user&.send_password_reset_email!
  end

  private

  def user
    @user ||= User.find_by(email:)
  end
end
