class EnterLotteriesJob < ApplicationJob
  def perform(show_id:, user_id:)
    return if ENV['ENTER_LOTTERIES_JOB_DISABLED'].present?

    show = Show.find_by(id: show_id)
    return unless show

    user = User.find_by(id: user_id)
    return unless user

    EnterLotteriesService.new(show:, user:).call
  end
end
