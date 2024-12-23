class EnterLotteriesJob < ApplicationJob
  def perform(provider:, user_id:)
    user = User.find_by(id: user_id)
    return unless user

    LotteryBot.enter_lotteries(provider:, user:)
  end
end
