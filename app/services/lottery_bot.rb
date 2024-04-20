class LotteryBot
  class UnrecognizedShowError < StandardError; end

  def self.for(show:, user: nil)
    case show.provider
    when Show.providers.fetch(:broadway_direct)
      LotteryBots::BroadwayDirect.new(show:, user:)
    when Show.providers.fetch(:lucky_seat)
      LotteryBots::LuckySeat.new(show:, user:)
    else
      raise UnrecognizedShowError
    end
  end
end
