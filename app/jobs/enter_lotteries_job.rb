class EnterLotteriesJob < ApplicationJob
  def perform(show_code:, user_id:)
    return if ENV['ENTER_LOTTERIES_JOB_DISABLED'].present?

    show = Show.find_by(code: show_code)
    return unless show

    user = User.find_by(id: user_id)
    return unless user

    EnterLotteriesService.new(show:, user:).call
  end
end
