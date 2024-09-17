module LotteryBots
  module Telecharge
    class TrackLotteries
      include Common

      def self.call
        new.call
      end

      private_class_method :new

      def call
        driver.get(BASE_URL)

        login(admin_user.telecharge_accounts.facebook.sole) # TODO: support other providers

        driver.get(LOTTERY_PAGE_URL)

        lottery_rows.map(&method(:track_lottery))
      ensure
        quit
      end

      private

      def track_lottery(lottery_row)
        return if lottery_row.text.match?(LOTTERY_ENTERED_REGEX)

        lottery = materialize_lottery(lottery_row)
        lottery_info = build_lottery_info(lottery_row)
        lottery.track!(lottery_info:)
      rescue MissingShowError => e
        Rollbar.critical(e)
      end

      def build_lottery_info(lottery_row)
        closes_at = parse_closes_at(lottery_row)
        ticket_limit = parse_ticket_limit(lottery_row)
        price_per_ticket = parse_price_per_ticket(lottery_row)

        LotteryInfo.new(status: LotteryInfo.statuses.fetch(:open), closes_at:, ticket_limit:, price_per_ticket:)
      end

      def parse_closes_at(lottery_row)
        lottery_popup = open_lottery_popup(lottery_row)
        closes_at = lottery_popup.find_element(By.CLASS_NAME, 'lottery-entry-window').find_element(By.CLASS_NAME, 'time-span').text
        close_lottery_popup(lottery_popup)

        begin
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(closes_at, DATE_TIME_FORMAT) }
        rescue ArgumentError
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(closes_at) }
        end
      end

      def parse_ticket_limit(lottery_row)
        ticket_options = lottery_row.find_element(By.CLASS_NAME, 'lottery_show_tickets').find_elements(By.TAG_NAME, 'option')
        ticket_options.map { |option| option.text.to_i }.max
      end

      def parse_price_per_ticket(lottery_row)
        lottery_row.find_element(By.CLASS_NAME, 'lottery_show_price_discount').text.strip.to_money
      end
    end
  end
end
