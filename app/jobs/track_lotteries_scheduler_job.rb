class TrackLotteriesSchedulerJob < ApplicationJob
  def perform
    Show.pluck(:id).each do |show_id|
      TrackLotteriesJob.perform_later(show_id:)
    end
  end
end
