module LotteryBots
  class BroadwayDirect < Base
    BASE_URL = 'https://lottery.broadwaydirect.com'.freeze
    DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'

    def call
      driver.get("#{BASE_URL}/show/#{show.path}")

      wait.until { driver.find_element(:class, 'lotteries-row') } # wait for lottery rows

      lottery_rows = driver.find_elements(:class, 'lotteries-row')
      lottery_rows.map(&method(:handle_row))

      driver.quit
    end

    private

    def handle_row(lottery_row)
      lottery_details = lottery_row.find_elements(:tag_name, :td)
      show_time = parse_show_time(lottery_details[0])
      status, opens_at, closes_at = parse_status(lottery_details[1])
      ticket_limit = parse_ticket_limit(lottery_details[2])
      price_per_ticket = parse_price_per_ticket(lottery_details[3])

      lottery = Lottery.create_or_find_by!(show:, show_time:)
      LotteryInfo.create!(lottery:, status:, opens_at:, closes_at:, ticket_limit:, price_per_ticket:)
      return unless lottery.open?

      enter_lottery!(lottery_row)
    end

    def enter_lottery!(lottery_row)
      link = lottery_row.find_element(:class, 'enter-lottery-link')
      link.click

      wait.until { driver.find_element(:tag_name, :iframe) } # wait for lottery entry iframe

      iframes = driver.find_elements(:tag_name, :iframe)
      iframe = iframes.find { |ifr| ifr.attribute(:src).match?(/enter-lottery/) }
      driver.switch_to.frame(iframe)

      debugger

      # button = wait.until { driver.find_element(:tag_name, :input) } # wait for cloudflare verification button

      # button.click

      # element = wait.until { driver.find_element(:id, 'dlslot_name_first') } # wait for lottery entry form
    end

    def parse_show_time(element)
      Time.strptime(element.text.strip, DATE_TIME_FORMAT)
    end

    def parse_status(element)
      status_text = element.text.strip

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
        Time.strptime(opens_at, DATE_TIME_FORMAT)
      rescue ArgumentError
        Time.zone.parse(opens_at)
      end
    end

    def parse_closes_at(string)
      closes_at = string.delete_prefix('Active/ Closes ').gsub(' at ', ' ')

      begin
        Time.strptime(closes_at, DATE_TIME_FORMAT)
      rescue ArgumentError
        Time.zone.parse(closes_at)
      end
    end

    def parse_ticket_limit(element)
      element.text.strip.to_i
    end

    def parse_price_per_ticket(element)
      element.text.strip.to_money
    end
  end
end
