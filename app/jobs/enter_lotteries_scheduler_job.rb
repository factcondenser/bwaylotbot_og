class EnterLotteriesSchedulerJob < ApplicationJob
  def perform
    User.in_batches do |batch|
      batch.pluck(:id).each do |user_id|
        Show.providers.each_key do |provider|
          EnterLotteriesJob.perform_later(provider:, user_id:)
        end
      end
    end

    # ShowSelection.where(show_id: currently_open_show_ids).find_each do |show_selection|
    #   user_id = show_selection.user_id
    #   show_id = show_selection.show_id
    #   next if user_already_entered_all_lotteries_for_show?(user_id:, show_id:)

    #   EnterLotteriesJob.perform_later(show_code: show_code_by_show_id[show_id], user_id:)
    # end
  end

  # private

  # def currently_open_show_ids
  #   currently_open_lotteries_by_show_id.keys
  # end

  # def user_already_entered_all_lotteries_for_show?(user_id:, show_id:)
  #   lotteries = currently_open_lotteries_by_show_id[show_id]
  #   entered_lottery_ids = LotteryEntry.where(user_id:, lottery_id: lotteries.pluck(:id)).pluck(:lottery_id)
  #   lotteries.all? { |lottery| entered_lottery_ids.include?(lottery.id) }
  # end

  # def currently_open_lotteries_by_show_id
  #   @currently_open_lotteries_by_show_id ||= Lottery.open.group_by(&:show_id)
  # end

  # def show_code_by_show_id
  #   @show_code_by_show_id = Show.where(id: currently_open_show_ids).pluck(:id, :code).index_by(&:first)
  # end
end
