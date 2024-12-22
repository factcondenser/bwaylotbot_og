class TrackShowsJob < ApplicationJob
  def perform(provider:)
    return if ENV['TRACK_SHOWS_JOB_DISABLED'].present?

    LotteryBot.track_shows(provider:)
  end
end
