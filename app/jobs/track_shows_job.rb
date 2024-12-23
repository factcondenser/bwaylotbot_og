class TrackShowsJob < ApplicationJob
  def perform(provider:)
    LotteryBot.track_shows(provider:)
  end
end
