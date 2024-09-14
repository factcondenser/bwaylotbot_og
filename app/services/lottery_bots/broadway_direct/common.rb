module LotteryBots
  module BroadwayDirect
    module Common
      include ::Drivable

      BASE_URL = 'https://lottery.broadwaydirect.com'.freeze
      DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'

      private

      def lottery_rows
        return @lottery_rows if defined?(@lottery_rows)

        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lotteries-row']))

        @lottery_rows = driver.find_elements(By.CLASS_NAME, 'lotteries-row')
      end

      def materialize_lottery(lottery_details)
        show_time = parse_show_time(lottery_details)
        Lottery.unscoped.create_or_find_by!(show:, show_time:)
      end

      def parse_show_time(lottery_details)
        show_time_text = lottery_details[0].text.strip
        Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(show_time_text, DATE_TIME_FORMAT) }
      end

      def parse_ticket_limit(lottery_details)
        lottery_details[2].text.strip.to_i
      end
    end
  end
end
