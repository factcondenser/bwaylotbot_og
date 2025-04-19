module LotteryBots
  module LuckySeat
    class TrackLotteriesForShow < Base
      include FunctionalObject

      attr_internal :show, :driver

      DATE_TIME_FORMAT = '%A, %B %e, %Y %l:%M %p'.freeze # e.g. 'Friday, March 9, 2024 7:00 PM'
      DATE_REGEX = /(#{Date::DAYNAMES.join('|')}), (#{Date::MONTHNAMES.compact.join('|')}) (#{[*(1..31)].join('|')}), \d{4}/
      TIME_REGEX = /1?\d:[0-5]\d [AP]M/
      DATE_TIME_REGEX = /#{DATE_REGEX.source}\s+#{TIME_REGEX.source}/
      LOTTERIES_CLOSED_TEXT = 'Closed For Entries'.freeze

      def call
        driver.get("#{BASE_URL}/shows/#{show.path}")
        return if lotteries_closed?

        lottery_rows.each { |lottery_row| track_lottery(lottery_row) }
      end

      private

      def lotteries_closed?
        pause_for(expected.presence_of_element_located([By.XPATH, "//h2[contains(text(), '#{LOTTERIES_CLOSED_TEXT}')]"])).present?
      end

      def lottery_rows
        divs = entry_form.find_elements(By.TAG_NAME, 'div')
        divs.select { |div| div.text.match?(DATE_TIME_REGEX) }
      end

      def entry_form
        wait_for(expected.presence_of_element_located([By.XPATH, "//div[@class='w-full']"]))
      end

      def track_lottery(lottery_row)
        parse_show_times(lottery_row).each do |show_time|
          lottery = materialize_lottery(show_time)
          lottery_info = build_lottery_info(show_time)
          lottery.track!(lottery_info:)
        end
      end

      def parse_show_times(lottery_row)
        date, times = lottery_row.text.split("\n")
        times.scan(TIME_REGEX).map { |time| parse_show_time(date, time) }
      end

      def parse_show_time(date, time)
        Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime("#{date} #{time}", DATE_TIME_FORMAT) }
      end

      def materialize_lottery(show_time)
        Lottery.unscoped.create_or_find_by!(show:, show_time:)
      end

      def build_lottery_info(show_time)
        closes_at = (show_time - 1.day).change(hour: next_closes_at.hour, min: next_closes_at.min)

        LotteryInfo.new(status: LotteryInfo.statuses.fetch(:open), closes_at:, ticket_limit:, price_per_ticket:)
      end

      def next_closes_at
        @next_closes_at ||= Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(next_closes_at_string) }
      end

      def next_closes_at_string
        info_text.match(/Entries close\n(#{DATE_TIME_REGEX.source})/).captures.first
      end

      def price_per_ticket
        @price_per_ticket ||= price_per_ticket_text.match(/Enter for a chance to purchase (\$.+) Lucky Seats/).captures.first.to_money
      end

      def price_per_ticket_text
        driver.find_element(By.XPATH, "//p[contains(text(), 'purchase $')]").text
      end
    end
  end
end
