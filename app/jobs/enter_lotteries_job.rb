class EnterLotteriesJob < ApplicationJob
  def perform(user_id:)
    user = User.find_by(id: user_id)
    return unless user

    EnterLotteriesService.new(user:).call
  end
end
