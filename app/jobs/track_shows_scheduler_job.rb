class TrackShowsSchedulerJob < ApplicationJob
  def perform
    Show.providers.each_key do |provider|
      TrackShowsJob.perform_later(provider:)
    end
  end
end
