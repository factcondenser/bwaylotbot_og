class TrackLotteriesService
  def initialize(show:)
    @show = show
  end

  def call
    LotteryBot.for(show:).track_lotteries
  end

  private

  attr_reader :show
end
