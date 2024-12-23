class TrackLotteriesJob < ApplicationJob
  def perform(provider:)
    LotteryBot.track_lotteries(provider:)
  end
end
