class Confirmation
  include ActiveModel::API

  attr_accessor :email

  validates :email, format: ApplicationRecord::VALID_EMAIL_REGEX

  def send!
    user&.send_confirmation_email!
  end

  private

  def user
    @user ||= User.find_by(email:)
  end
end
