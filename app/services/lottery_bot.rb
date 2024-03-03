class LotteryBot
  class UnrecognizedShowError < StandardError; end

  def self.for(user:, show:, driver:)
    case show.code
    when *LotteryBots::BroadwayDirect::SUPPORTED_SHOWS
      LotteryBots::BroadwayDirect.new(user:, show:, driver:)
    when *LotteryBots::LuckySeat::SUPPORTED_SHOWS
      LotteryBots::LuckySeat.new(user:, show:, driver:)
    else
      raise UnrecognizedShowError
    end
  end
end
