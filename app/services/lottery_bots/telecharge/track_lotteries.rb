module LotteryBots
  module Telecharge
    class TrackLotteries
      include Common

      DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'
      LOTTERY_ENTERED_REGEX = /lottery entered/i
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

        lottery_events_block = wait_for(expected.presence_of_element_located([By.ID, 'lottery_block_events']))

        @lottery_rows = lottery_events_block.find_elements(By.CLASS_NAME, 'lottery_show')
      end

      def track_lottery(lottery_row)
        return if lottery_row.text.match?(LOTTERY_ENTERED_REGEX)

        lottery = materialize_lottery(lottery_row)
        lottery_info = build_lottery_info(lottery_row)
        lottery.track!(lottery_info:)
      end

      def materialize_lottery(lottery_row)
        name = parse_show_name(lottery_row)
        show = Show.find_by!(name:)
        show_time = parse_show_time(lottery_row)

        Lottery.unscoped.create_or_find_by!(show:, show_time:)
      end

      def parse_show_name(lottery_row)
        lottery_popup = open_lottery_popup(lottery_row)
        show_name = lottery_popup.find_element(By.CLASS_NAME, 'lottery-title').text.strip
        close_lottery_popup(lottery_popup)

        show_name
      end

      def parse_show_time(lottery_row)
        show_time = lottery_row.find_element(By.CLASS_NAME, 'lottery_show_date').text.strip

        begin
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(show_time, DATE_TIME_FORMAT) }
        rescue ArgumentError
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(show_time) }
        end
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

      def open_lottery_popup(lottery_row)
        lottery_row.find_element(By.CLASS_NAME, 'lottery_show_description').find_element(By.TAG_NAME, 'a').click
        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lottery-popup']))
      end

      def close_lottery_popup(lottery_popup)
        lottery_popup.find_element(By.CLASS_NAME, 'mfp-close').click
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
