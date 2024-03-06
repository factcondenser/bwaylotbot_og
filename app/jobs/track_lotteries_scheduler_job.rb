class TrackLotteriesSchedulerJob < ApplicationJob
  def perform
    Show.pluck(:id).each do |show_id|
      # TODO: change to perform_later once Resque or Sidekiq is supported
      TrackLotteriesJob.perform_now(show_id:)
    end
  end
end
