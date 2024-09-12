module LotteryBots
  module LuckySeat
    class TrackLotteries
      include Common

      def self.call
        new.call
      end

      private_class_method :new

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
