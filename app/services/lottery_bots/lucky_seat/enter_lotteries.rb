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
        return unless user.should_enter_lotteries_for_lucky_seat?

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
