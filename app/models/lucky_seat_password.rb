class LuckySeatPassword < ApplicationRecord
  has_secure_password

  belongs_to :user

  validates :user, uniqueness: true
end
