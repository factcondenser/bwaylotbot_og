module LotteryBots
  module Telecharge
    class TrackLotteries
      include Common

      # DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'
      LOTTERIES_CLOSED_REGEX = /check back/

      def self.call
        new.call
      end

      private_class_method :new

      def call
        driver.get(BASE_URL)

        login(admin_user)

        driver.get(LOTTERY_PAGE_URL)
        return if lotteries_closed?

        lottery_rows.map(&method(:track_lottery))
      ensure
        quit
      end

      private

      # TODO: implement this
      def lotteries_closed?
        false
        # wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'rowHeader']))

        # row_headers = driver.find_elements(By.CLASS_NAME, 'rowHeader')
        # row_headers.first.text.match?(LOTTERIES_CLOSED_REGEX)
      end

      def lottery_rows
        return @lottery_rows if defined?(@lottery_rows)

        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lottery_show']))

        @lottery_rows = driver.find_elements(By.CLASS_NAME, 'lottery_show')
      end

      def track_lottery(_lottery_row)
        # debugger

        # parse_show_times(lottery_row).each do |show_time|
        #   lottery = materialize_lottery(show_time)
        #   lottery_info = build_lottery_info(show_time)
        #   lottery.track!(lottery_info:)
        # end
      end

      # def materialize_lottery(show_time)
      #   Lottery.unscoped.create_or_find_by!(show:, show_time:)
      # end

      # def build_lottery_info(show_time)
      #   closes_at = (show_time - 1.day).change(hour: next_closes_at.hour, min: next_closes_at.min)

      #   LotteryInfo.new(status: LotteryInfo.statuses.fetch(:open), closes_at:, ticket_limit:, price_per_ticket:)
      # end
    end
  end
end

# price_per_ticket_cents:
# ticket_limit:
# status: LotteryInfo.statuses.fetch(:open),
# closes_at:

# Phone number entry field for texts!
