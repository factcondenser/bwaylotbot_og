module LotteryBots
  module BroadwayDirect
    class TrackLotteries
      include Common

      def self.call
        new.call
      end

      private_class_method :new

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
