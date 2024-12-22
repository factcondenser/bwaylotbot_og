class LotteryBot
  class << self
    def enter_lotteries(provider:, user:)
      "LotteryBots::#{provider.camelize}::EnterLotteries".constantize.call(user:)
    end

    def track_lotteries(provider:)
      "LotteryBots::#{provider.camelize}::TrackLotteries".constantize.call
    end

    def track_shows(provider:)
      "LotteryBots::#{provider.camelize}::TrackShows".constantize.call
    end
  end
end
