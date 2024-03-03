class LotteryBot
  class UnrecognizedShowError < StandardError; end

  def self.for(show:)
    case show.code
    when *LotteryBots::BroadwayDirect::SUPPORTED_SHOWS
      LotteryBots::BroadwayDirect.new(show:)
    when *LotteryBots::LuckySeat::SUPPORTED_SHOWS
      LotteryBots::LuckySeat.new(show:)
    else
      raise UnrecognizedShowError
    end
  end
end
