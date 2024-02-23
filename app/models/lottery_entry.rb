class LotteryEntry < ApplicationRecord
  belongs_to :lottery
  belongs_to :user

  validates :user, uniqueness: { scope: :lottery }
end
