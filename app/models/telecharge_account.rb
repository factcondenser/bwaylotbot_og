class TelechargeAccount < ApplicationRecord
  MAX_ACCOUNTS = 3

  belongs_to :user

  encrypts :password

  validates :email, uniqueness: {scope: :provider}, format: VALID_EMAIL_REGEX
  validates :password, presence: true

  enum :provider, {facebook: 0, linkedin: 1, twitter: 2}

  def pretty_provider
    case provider
    when 'facebook'
      'Facebook'
    when 'linkedin'
      'LinkedIn'
    when 'twitter'
      'X'
    else
      'Unrecognized'
    end
  end
end
