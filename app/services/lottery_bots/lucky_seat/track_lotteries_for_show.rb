module LotteryBots
  module LuckySeat
    class TrackLotteriesForShow
      include Common

      DATE_TIME_FORMAT = '%A, %B %e, %Y %l:%M %p'.freeze # e.g. 'Friday, March 9, 2024 7:00 PM'
      TIME_REGEX = /1?\d:[0-5]\d [AP]M/
      LOTTERIES_CLOSED_REGEX = /CHECK BACK LATER!/

      def self.call(show:, driver:)
        new(show:, driver:).call
      end

      def initialize(show:, driver:)
        @show = show
        @driver = driver
      end
      private_class_method :new

      def call
        driver.get("#{BASE_URL}/shows/#{show.path}")
        return if lotteries_closed?

        lottery_rows.each(&method(:track_lottery))
      end

      private

      attr_reader :show, :driver

      def lotteries_closed?
        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'rowHeader']))

        row_headers = driver.find_elements(By.CLASS_NAME, 'rowHeader')
        row_headers.first.text.match?(LOTTERIES_CLOSED_REGEX)
      end

      def lottery_rows
        rows = entry_form.find_elements(By.CLASS_NAME, 'row')
        rows.select { |row| row.text.match?(TIME_REGEX) }
      end

      def entry_form
        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'entryForm']))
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
        @next_closes_at ||= Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(info_texts['ENTRIES CLOSE']) }
      end

      def ticket_limit
        @ticket_limit ||= info_texts['TICKET LIMIT'].to_i
      end

      def price_per_ticket
        @price_per_ticket ||= info_texts['PRICE'].to_money
      end

      def info_texts
        @info_texts ||= driver.find_elements(By.CLASS_NAME, 'row').map(&:text)
                              .each_with_object({}) do |text, hsh|
                                key, val = text.split("\n")
                                hsh[key] = val
                              end
      end
    end
  end
end
