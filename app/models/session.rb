class Session
  include ActiveModel::API

  validate :email_and_password_are_correct
  validate :user_is_confirmed

  attr_writer :email, :password

  def user
    return @user if defined?(@user)

    @user = User.authenticate_by(email:, password:)
  end

  private

  attr_reader :email, :password

  def email_and_password_are_correct
    return if user

    errors.add(:base, 'The provided email and password combination is invalid.')
  end

  def user_is_confirmed
    return if !user || user.confirmed?

    errors.add(:base, 'This account is pending confirmation.')
  end
end
