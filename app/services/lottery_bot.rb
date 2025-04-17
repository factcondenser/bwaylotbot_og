class LotteryBot
  class << self
    def enter_lotteries(provider:, user:)
      "LotteryBots::#{provider.to_s.camelize}::EnterLotteries".constantize.call(user:)
    end

    def track_lotteries(provider:)
      "LotteryBots::#{provider.to_s.camelize}::TrackLotteries".constantize.call
    end

    def track_shows(provider:)
      "LotteryBots::#{provider.to_s.camelize}::TrackShows".constantize.call
    end
  end
end
