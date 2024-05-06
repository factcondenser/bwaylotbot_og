class LotteryBot
  class UnrecognizedShowError < StandardError; end

  def self.for(show:, user: nil)
    case show.provider
    when 'broadway_direct'
      LotteryBots::BroadwayDirect.new(show:, user:)
    when 'lucky_seat'
      LotteryBots::LuckySeat.new(show:, user:)
    when 'telecharge'
      LotteryBots::Telecharge.new(show:, user:)
    else
      raise UnrecognizedShowError
    end
  end
end
