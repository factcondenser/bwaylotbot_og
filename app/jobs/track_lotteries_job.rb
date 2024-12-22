class TrackLotteriesJob < ApplicationJob
  def perform(provider:)
    return if ENV['TRACK_LOTTERIES_JOB_DISABLED'].present?

    LotteryBot.track_lotteries(provider:)
  end
end
