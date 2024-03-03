class TrackLotteriesJob < ApplicationJob
  def perform(show_id:)
    return if ENV['TRACK_LOTTERIES_JOB_DISABLED'].present?

    show = Show.find_by(id: show_id)
    return unless show

    TrackLotteriesService.new(show:).call
  end
end
