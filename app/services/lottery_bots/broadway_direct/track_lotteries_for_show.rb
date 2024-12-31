module LotteryBots
  module BroadwayDirect
    class TrackLotteriesForShow < Base
      LOTTERIES_CLOSED_REGEX = /No upcoming lotteries/

      def self.call(show:, driver:)
        new(show:, driver:).call
      end

      def initialize(show:, driver:)
        @show = show
        @driver = driver

        super()
      end
      private_class_method :new

      def call
        driver.get("#{BASE_URL}/show/#{show.path}")
        return if lotteries_closed?

        lottery_rows.each { |lottery_row| track_lottery(lottery_row) }
      end

      private

      attr_reader :show, :driver

      def lotteries_closed?
        lottery_rows.first.text.match?(LOTTERIES_CLOSED_REGEX)
      end

      def track_lottery(lottery_row)
        lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
        lottery = materialize_lottery(lottery_details)
        lottery_info = build_lottery_info(lottery_details)
        lottery.track!(lottery_info:)
      end

      def build_lottery_info(lottery_details)
        status, opens_at, closes_at = parse_status(lottery_details)
        ticket_limit = parse_ticket_limit(lottery_details)
        price_per_ticket = parse_price_per_ticket(lottery_details)

        LotteryInfo.new(status:, opens_at:, closes_at:, ticket_limit:, price_per_ticket:)
      end

      def parse_status(lottery_details)
        status_text = lottery_details[1].text.strip

        case status_text
        when /\AOpens/
          opens_at = parse_opens_at(status_text)
          [LotteryInfo.statuses.fetch(:upcoming), opens_at, nil]
        when /\AActive/
          closes_at = parse_closes_at(status_text)
          [LotteryInfo.statuses.fetch(:open), nil, closes_at]
        when /\AClosed/
          [LotteryInfo.statuses.fetch(:closed), nil, nil]
        end
      end

      def parse_opens_at(string)
        opens_at = string.delete_prefix('Opens ').gsub(' at ', ' ')

        begin
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(opens_at, DATE_TIME_FORMAT) }
        rescue ArgumentError
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(opens_at) }
        end
      end

      def parse_closes_at(string)
        closes_at = string.delete_prefix('Active/ Closes ').gsub(' at ', ' ')

        begin
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(closes_at, DATE_TIME_FORMAT) }
        rescue ArgumentError
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(closes_at) }
        end
      end

      def parse_ticket_limit(lottery_details)
        lottery_details[2].text.strip.to_i
      end

      def parse_price_per_ticket(lottery_details)
        lottery_details[3].text.strip.to_money
      end
    end
  end
end

data_path = os.path.abspath(os.path.expanduser(d))
p = pathlib.Path(self.data_path)
files = list(p.rglob("*chromedriver*"))
most_recent = max(files, key=lambda f: f.stat().st_mtime)
