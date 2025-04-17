module LotteryBots
  module BroadwayDirect
    class EnterLotteries < Base
      include FunctionalObject

      attr_internal :user

      def call
        return unless user.should_enter_lotteries_for_provider?(provider: :broadway_direct)

        Show.broadway_direct.each do |show|
          next unless user.should_enter_lotteries_for_show?(show:)

          EnterLotteriesForShow.call(user:, show:, driver:)
        end
      ensure
        quit
      end
    end
  end
end
