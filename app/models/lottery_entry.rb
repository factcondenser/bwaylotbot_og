class LotteryEntry < ApplicationRecord
  belongs_to :lottery
  belongs_to :user
end
