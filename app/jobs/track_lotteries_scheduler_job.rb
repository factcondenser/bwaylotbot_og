class TrackLotteriesSchedulerJob < ApplicationJob
  def perform
    Show.providers.each_key do |provider|
      TrackLotteriesJob.perform_later(provider:)
    end
  end
end
