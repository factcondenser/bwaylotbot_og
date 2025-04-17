module LotteryBots
  module LuckySeat
    class TrackLotteries < Base
      include FunctionalObject

      def call
        login(admin_user)

        Show.lucky_seat.each do |show|
          TrackLotteriesForShow.call(show:, driver:)
        end
      ensure
        quit
      end
    end
  end
end
