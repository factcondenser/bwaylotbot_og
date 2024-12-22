module LotteryBots
  module LuckySeat
    class TrackLotteries < Base
      include Trackable

      def call
        driver.get("#{BASE_URL}/account/login")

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
