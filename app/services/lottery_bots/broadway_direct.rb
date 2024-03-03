module LotteryBots
  class BroadwayDirect < Base
    BASE_URL = 'https://lottery.broadwaydirect.com'.freeze
    DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'
    SUPPORTED_SHOWS = %w[aladdin mj six sweeney_todd lion_king wicked].freeze

    def call
      driver.get("#{BASE_URL}/show/#{show.path}")

      # wait.until { driver.find_element(By.CLASS, 'lotteries-row') } # wait for lottery rows
      wait.until(expected.presence_of_element_located([By.CLASS_NAME, 'lotteries-row'])) # wait for lottery rows

      lottery_rows = driver.find_elements(By.CLASS_NAME, 'lotteries-row')
      lottery_rows.map(&method(:handle_row))

    end

    private

    def handle_row(lottery_row)
      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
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
      link = lottery_row.find_element(By.CLASS_NAME, 'enter-lottery-link')
      link.click

      # wait.until { driver.find_element(By.TAG_NAME, 'iframe') } # wait for lottery entry iframe
      wait.until(expected.presence_of_element_located([By.TAG_NAME, 'iframe'])) # wait for lottery entry iframe

      iframes = driver.find_elements(By.TAG_NAME, 'iframe')
      iframe = iframes.find { |ifr| ifr.get_attribute('src').match?(/enter-lottery/) }
      driver.switch_to.frame(iframe)

      # element = wait.until { driver.find_element(By.ID, 'dlslot_name_first') } # wait for lottery entry form
      wait.until(expected.presence_of_element_located([By.ID, 'dlslot_name_first'])) # wait for lottery entry form

      driver.maximize_window # ensure agree checkbox is visible in iframe
      inputs = driver.find_elements(By.TAG_NAME, 'input')
                     .index_by { |element| element.get_attribute(By.ID) }
      inputs['dlslot_name_first'].send_keys(user.first_name)
      inputs['dlslot_name_last'].send_keys(user.last_name)
      inputs['dlslot_email'].send_keys(user.email)
      inputs['dlslot_dob_month'].send_keys(user.dob_month)
      inputs['dlslot_dob_day'].send_keys(user.dob_day)
      inputs['dlslot_dob_year'].send_keys(user.dob_year)
      inputs['dlslot_zip'].send_keys(user.zipcode)
      inputs['dlslot_agree'] # TODO: click this somehow # maybe driver.execute_script("window.scrollTo(0, document.body.scrollHeight);")

      selects = driver.find_elements(By.TAG_NAME, 'select').index_by { |element| element.get_attribute(By.ID) }


      debugger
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
