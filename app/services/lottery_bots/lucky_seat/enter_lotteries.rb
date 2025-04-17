module LotteryBots
  module LuckySeat
    class EnterLotteries < Base
      include Enterable

      def call
        return unless user.should_enter_lotteries_for_provider?(provider: :lucky_seat)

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
