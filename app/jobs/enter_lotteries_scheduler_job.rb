class EnterLotteriesSchedulerJob < ApplicationJob
  def perform
    User.in_batches do |batch|
      batch.pluck(:id).each do |user_id|
        Show.providers.each_key do |provider|
          EnterLotteriesJob.perform_later(provider:, user_id:)
        end
      end
    end
  end
end
