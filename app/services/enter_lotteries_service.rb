class EnterLotteriesService
  def initialize(show:, user:)
    @show = show
    @user = user
  end

  def call
    LotteryBot.for(show:, user:).enter_lotteries
  end

  private

  attr_reader :show, :user
end
