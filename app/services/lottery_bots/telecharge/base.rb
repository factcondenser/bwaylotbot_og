module LotteryBots
  module Telecharge
    class Base < LotteryBots::Base
      BASE_URL = 'https://rush.telecharge.com'.freeze
      LOTTERY_PAGE_PATH = '/st/lottery_select/?key=BROADWAY&source=iframe'.freeze
      LOTTERY_PAGE_URL = "https://my.socialtoaster.com#{LOTTERY_PAGE_PATH}".freeze
      LOTTERY_ENTERED_REGEX = /lottery entered/i
      DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'

      private

      def login(account)
        Helpers::Login.call(account:, driver:)
      end

      def admin_user
        @admin_user ||= User.admin.sample
      end

      def lottery_rows
        return @lottery_rows if defined?(@lottery_rows)

        lottery_events_block = wait_for(expected.presence_of_element_located([By.ID, 'lottery_block_events']))

        @lottery_rows = lottery_events_block.find_elements(By.CLASS_NAME, 'lottery_show')
      end

      def materialize_lottery(lottery_row)
        show = fetch_show(lottery_row)
        show_time = parse_show_time(lottery_row)

        Lottery.unscoped.create_or_find_by!(show:, show_time:)
      end

      def fetch_show(lottery_row)
        name = parse_show_name(lottery_row)
        Show.find_by!(name:)
      rescue ActiveRecord::RecordNotFound
        raise MissingShowError, "Show not found: #{name}"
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

      def open_lottery_popup(lottery_row)
        tries(4) { lottery_row.find_element(By.CLASS_NAME, 'lottery_show_description').find_element(By.TAG_NAME, 'a').click }
        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lottery-popup']))
      end

      def close_lottery_popup(lottery_popup)
        tries(4) { lottery_popup.find_element(By.CLASS_NAME, 'mfp-close').click }
      end
    end
  end
end
