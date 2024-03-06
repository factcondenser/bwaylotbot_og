class LotteryBot
  class UnrecognizedShowError < StandardError; end

  def self.for(show:, user: nil)
    case show.code
    when *LotteryBots::BroadwayDirect::SUPPORTED_SHOWS
      LotteryBots::BroadwayDirect.new(show:, user:)
    when *LotteryBots::LuckySeat::SUPPORTED_SHOWS
      LotteryBots::LuckySeat.new(show:, user:)
    else
      raise UnrecognizedShowError
    end
  end
end
