class TelechargeAccount < ApplicationRecord
  MAX_ACCOUNTS = 3
  PRETTY_PROVIDER = {
    facebook: 'Facebook',
    linkedin: 'LinkedIn',
    twitter: 'X',
  }.with_indifferent_access
  VALID_TWITTER_USERNAME_REGEX = /\A@?(\w){1,15}\z/

  belongs_to :user

  encrypts :password

  validates :email, uniqueness: {scope: :provider}, format: VALID_EMAIL_REGEX
  validates :password, presence: true
  validates :username, presence: true, format: VALID_TWITTER_USERNAME_REGEX, if: :twitter?

  enum :provider, {facebook: 0, linkedin: 1, twitter: 2}

  def pretty_provider
    PRETTY_PROVIDER[provider]
  end
end
