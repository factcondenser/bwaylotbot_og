class Session
  include ActiveModel::API

  attr_reader :email, :user
  attr_writer :password

  validate :email_and_password_are_correct

  def email=(value)
    @email = value
    @user = User.find_by(email:)
  end

  private

  attr_reader :password

  def email_and_password_are_correct
    return if user&.authenticate(password)

    errors.add(:base, 'The provided email and password combination is invalid.')
  end
end
