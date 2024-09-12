module LotteryBots
  module BroadwayDirect
    class TrackShows
      include Common

      def self.call
        new.call
      end

      private_class_method :new

      def call
        driver.get(BASE_URL)

        debugger
      ensure
        quit
      end
    end
  end
end
