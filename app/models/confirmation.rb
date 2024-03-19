class Confirmation
  include ActiveModel::API

  validates :email, format: ApplicationRecord::VALID_EMAIL_REGEX

  attr_accessor :email

  def send!
    user&.send_confirmation_email!
  end

  private

  def user
    @user ||= User.find_by(email:)
  end
end
