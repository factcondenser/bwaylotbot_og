module LotteryBots
  module BroadwayDirect
    class TrackShows < Base
      include Trackable

      def call
        driver.get(BASE_URL)

        debugger
      ensure
        quit
      end
    end
  end
end
