class EnterLotteriesService
  def initialize(show:, user:)
    @show = show
    @user = user
  end

  def call
    LotteryBot.for(show:).enter_lotteries(user:)
  end

  private

  attr_reader :show, :user
end
