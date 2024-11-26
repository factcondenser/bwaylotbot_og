class TrackShowsJob < ApplicationJob
  def perform(provider:)
    return if ENV['TRACK_SHOWS_JOB_DISABLED'].present?

    "LotteryBots::#{provider.camelize}::TrackShows".constantize.call
  end
end
