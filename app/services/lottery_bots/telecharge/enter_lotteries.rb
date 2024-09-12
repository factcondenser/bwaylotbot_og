module LotteryBots
  module Telecharge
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
        return unless user.telecharge_account
        return unless Show.telecharge.any? { |show| user.should_enter_lotteries_for_show?(show:) }

        driver.get(BASE_URL)

        login(user)

        driver.get(LOTTERY_PAGE_URL)
      ensure
        quit
      end

      private

      attr_reader :user
    end
  end
end
