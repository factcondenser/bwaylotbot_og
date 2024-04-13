class TrackLotteriesSchedulerJob < ApplicationJob
  def perform
    Show.pluck(:id).each do |show_id|
      # TODO: break this down by provider instead of show.
      TrackLotteriesJob.perform_later(show_id:)
    end
  end
end
