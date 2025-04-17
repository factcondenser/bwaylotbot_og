module LotteryBots
  module BroadwayDirect
    class TrackLotteries < Base
      include FunctionalObject

      def call
        Show.broadway_direct.each do |show|
          TrackLotteriesForShow.call(show:, driver:)
        end
      ensure
        quit
      end
    end
  end
end
