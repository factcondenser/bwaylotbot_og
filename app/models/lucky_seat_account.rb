class LuckySeatAccount < ApplicationRecord
  belongs_to :user

  encrypts :password

  validates :email, uniqueness: true, format: VALID_EMAIL_REGEX
  validates :user, uniqueness: true
end
