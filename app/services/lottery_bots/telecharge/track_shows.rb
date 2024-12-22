module LotteryBots
  module Telecharge
    class TrackShows < Base
      include Trackable

      def call
        driver.get(BASE_URL)

        # TODO: fill this in
      ensure
        quit
      end
    end
  end
end
