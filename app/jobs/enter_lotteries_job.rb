class EnterLotteriesJob < ApplicationJob
  def perform(provider:, user_id:)
    return if ENV['ENTER_LOTTERIES_JOB_DISABLED'].present?

    user = User.find_by(id: user_id)
    return unless user

    LotteryBot.enter_lotteries(provider:, user:)
  end
end
