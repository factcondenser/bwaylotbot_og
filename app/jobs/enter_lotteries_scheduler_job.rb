class EnterLotteriesSchedulerJob < ApplicationJob
  def perform
    # TODO: remove broadway_direct once entering lucky_seat is supported
    currently_open_lotteries_by_show_id = Lottery.broadway_direct.open.group_by(&:show_id)
    currently_open_show_ids = currently_open_lotteries_by_show_id.keys

    ShowSelection.where(show_id: currently_open_show_ids).find_each do |show_selection|
      show_id = show_selection.show_id
      user_id = show_selection.user_id
      lotteries = currently_open_lotteries_by_show_id[show_id]
      show = Show.find_by(id: show_id)
      user = User.find_by(id: user_id)
      next if user.first_name == 'Megan'
      puts "CHEESECAKE: processing #{show.code} for #{user.first_name} (open lotteries: #{lotteries.count})"
      next if lotteries.all? { |lottery| LotteryEntry.exists?(lottery_id: lottery.id, user_id:) }

      puts "CHEESECAKE: entering #{show.code} lotteries for #{user.first_name}"
      # TODO: change to perform_later once Resque or Sidekiq is supported
      EnterLotteriesJob.perform_now(show_id:, user_id:)
    end
  end
end
