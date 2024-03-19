class EnterLotteriesSchedulerJob < ApplicationJob
  def perform
    currently_open_lotteries_by_show_id = Lottery.open.group_by(&:show_id)
    currently_open_show_ids = currently_open_lotteries_by_show_id.keys

    ShowSelection.where(show_id: currently_open_show_ids).find_each do |show_selection|
      show_id = show_selection.show_id
      user_id = show_selection.user_id
      lotteries = currently_open_lotteries_by_show_id[show_id]
      next if user_id == 'e52c13ca-42e8-44ca-a7e6-232c4130a814' # skip Megan
      next if lotteries.all? { |lottery| LotteryEntry.exists?(lottery_id: lottery.id, user_id:) }

      # TODO: change to perform_later once Resque or Sidekiq is supported
      EnterLotteriesJob.perform_now(show_id:, user_id:)
    end
  end
end
