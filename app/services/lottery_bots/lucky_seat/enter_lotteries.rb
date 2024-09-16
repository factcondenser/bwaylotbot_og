module LotteryBots
  module LuckySeat
    class EnterLotteries
      include Common

      def self.call(user:)
        new(user:).call
      end

      def initialize(user:)
        @user = user
      end
      private_class_method :new

      def call
        return unless user.lucky_seat_account
        return unless Show.lucky_seat.any? { |show| user.should_enter_lotteries_for_show?(show:) }

        driver.get("#{BASE_URL}/account/login")

        login(user)

        Show.lucky_seat.each do |show|
          next unless user.should_enter_lotteries_for_show?(show:)

          EnterLotteriesForShow.call(user:, show:, driver:)
        end
      ensure
        quit
      end

      private

      attr_reader :user
    end
  end
end
