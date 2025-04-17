module LotteryBots
  module BroadwayDirect
    class TrackShows < Base
      include FunctionalObject

      def call
        driver.get(BASE_URL)

        # TODO: fill this in
      ensure
        quit
      end
    end
  end
end
