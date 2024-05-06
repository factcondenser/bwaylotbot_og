class TelechargeAccount < ApplicationRecord
  belongs_to :user

  encrypts :password

  validates :email, uniqueness: true, format: VALID_EMAIL_REGEX
  validates :user, uniqueness: true

  enum :provider, {facebook: 0, linkedin: 1, twitter: 2}
end
