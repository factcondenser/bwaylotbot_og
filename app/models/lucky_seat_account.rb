class LuckySeatAccount < ApplicationRecord
  has_secure_password

  belongs_to :user

  validates :email, uniqueness: true, format: VALID_EMAIL_REGEX
  validates :user, uniqueness: true
end
