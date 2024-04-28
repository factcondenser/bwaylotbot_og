class TrackLotteriesSchedulerJob < ApplicationJob
  def perform
    Show.pluck(:code).each do |show_code|
      TrackLotteriesJob.perform_later(show_code:)
    end
  end
end
