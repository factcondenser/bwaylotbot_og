class TrackLotteriesJob < ApplicationJob
  def perform(show_code:)
    return if ENV['TRACK_LOTTERIES_JOB_DISABLED'].present?

    show = Show.find_by(code: show_code)
    return unless show

    TrackLotteriesService.new(show:).call
  end
end
