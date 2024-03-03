class EnterLotteriesJob < ApplicationJob
  def perform
    currently_open_lotteries_by_show_id = Lottery.open_as_of(Time.current).group_by(&:show_id)
    currently_open_show_ids = currently_open_lotteries_by_show_id.keys

    ShowSelection.where(show_id: currently_open_show_ids).find_each do |show_selection|
      show_id = show_selection.show_id
      user_id = show_selection.user_id

      lotteries = currently_open_lotteries_by_show_id[show_id]
      next if lotteries.all? { |lottery| LotteryEntry.exists?(lottery_id: lottery.id, user_id:) }

      EnterLotteriesJob.perform_later(show_id:, user_id:)
    end
  end
end
