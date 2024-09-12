class TrackLotteriesJob < ApplicationJob
  def perform(provider:)
    return if ENV['TRACK_LOTTERIES_JOB_DISABLED'].present?

    "LotteryBots::#{provider.camelize}::TrackLotteries".constantize.call
  end
end
