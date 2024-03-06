module LotteryBots
  class BroadwayDirect < Base # rubocop:disable Metrics/ClassLength
    BASE_URL = 'https://lottery.broadwaydirect.com'.freeze
    DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'
    EASTERN_TIME_ZONE = 'America/New_York'.freeze
    SUPPORTED_SHOWS = %w[aladdin mj six sweeney_todd lion_king wicked].freeze

    def track_lotteries
      driver.get("#{BASE_URL}/show/#{show.path}")

      lottery_rows.map(&method(:track_lottery))
    ensure
      driver.quit
    end

    def enter_lotteries(user:)
      driver.get("#{BASE_URL}/show/#{show.path}")

      lottery_rows.map { |lottery_row| enter_lottery(lottery_row, user) }
    ensure
      driver.quit
    end

    private

    def lottery_rows
      wait.until(expected.presence_of_element_located([By.CLASS_NAME, 'lotteries-row']))

      driver.find_elements(By.CLASS_NAME, 'lotteries-row')
    end

    def track_lottery(lottery_row)
      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
      show_time = parse_show_time(lottery_details[0])

      lottery = Lottery.create_or_find_by!(show:, show_time:)
      lottery_info = build_lottery_info(lottery_details)
      return unless lottery_will_change?(lottery, lottery_info)

      ActiveRecord::Base.transaction do
        lottery.lottery_info&.discard!
        lottery.lottery_infos << lottery_info
      end
    end

    def build_lottery_info(lottery_details)
      status, opens_at, closes_at = parse_status(lottery_details[1])
      ticket_limit = parse_ticket_limit(lottery_details[2])
      price_per_ticket = parse_price_per_ticket(lottery_details[3])

      LotteryInfo.new(status:, opens_at:, closes_at:, ticket_limit:, price_per_ticket:)
    end

    def lottery_will_change?(lottery, lottery_info)
      (lottery.status != lottery_info.status) ||
        (lottery.opens_at != lottery_info.opens_at) ||
        (lottery.closes_at != lottery_info.closes_at) ||
        (lottery.ticket_limit != lottery_info.ticket_limit) ||
        (lottery.price_per_ticket != lottery_info.price_per_ticket)
    end

    def parse_show_time(element)
      Time.strptime(element.text.strip, DATE_TIME_FORMAT).in_time_zone(EASTERN_TIME_ZONE)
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
        Time.strptime(opens_at, DATE_TIME_FORMAT).in_time_zone(EASTERN_TIME_ZONE)
      rescue ArgumentError
        Time.zone.parse(opens_at).in_time_zone(EASTERN_TIME_ZONE)
      end
    end

    def parse_closes_at(string)
      closes_at = string.delete_prefix('Active/ Closes ').gsub(' at ', ' ')

      begin
        Time.strptime(closes_at, DATE_TIME_FORMAT).in_time_zone(EASTERN_TIME_ZONE)
      rescue ArgumentError
        Time.zone.parse(closes_at).in_time_zone(EASTERN_TIME_ZONE)
      end
    end

    def parse_ticket_limit(element)
      element.text.strip.to_i
    end

    def parse_price_per_ticket(element)
      element.text.strip.to_money
    end

    def enter_lottery(lottery_row, user)
      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
      show_time = parse_show_time(lottery_details[0])

      lottery = Lottery.create_or_find_by!(show:, show_time:)
      return unless lottery.open?

      link = lottery_row.find_element(By.CLASS_NAME, 'enter-lottery-link')
      link.click

      switch_to_entry_iframe
      fill_in_entry_inputs(user)
      fill_in_entry_selects(lottery, user)
      submit_entry_form
    end

    def switch_to_entry_iframe
      wait.until(expected.presence_of_element_located([By.TAG_NAME, 'iframe']))

      iframes = driver.find_elements(By.TAG_NAME, 'iframe')
      iframe = iframes.find { |ifr| ifr.get_attribute('src').match?(/enter-lottery/) }
      driver.switch_to.frame(iframe)
    end

    def fill_in_entry_inputs(user)
      wait.until(expected.presence_of_element_located([By.ID, 'dlslot_name_first']))

      driver.maximize_window # ensure agree checkbox is visible in iframe
      inputs = driver.find_elements(By.TAG_NAME, 'input')
                     .index_by { |element| element.get_attribute(By.ID) }
      inputs['dlslot_name_first'].send_keys(user.first_name)
      inputs['dlslot_name_last'].send_keys(user.last_name)
      inputs['dlslot_email'].send_keys(user.email)
      inputs['dlslot_dob_month'].send_keys(user.dob_month)
      inputs['dlslot_dob_day'].send_keys(user.dob_day)
      inputs['dlslot_dob_year'].send_keys(user.dob_year)
      inputs['dlslot_zip'].send_keys(user.zip_code)
      inputs['dlslot_agree'] # TODO: click this somehow # maybe driver.execute_script("window.scrollTo(0, document.body.scrollHeight);")

      debugger
      # element = driver.find_element(By.ID, 'dlslot_agree')
      # driver.switch_to.active_element
      # element.click
    end

    def fill_in_entry_selects(lottery, user)
      wait.until(expected.presence_of_element_located([By.ID, 'dlslot_ticket_qty']))

      selects = driver.find_elements(By.TAG_NAME, 'select').index_by { |element| element.get_attribute(By.ID) }
      debugger
      Select.new(selects['dlslot_ticket_qty']).select_by_visible_text(lottery.ticket_limit)
      Select.new(selects['dlslot_country']).select_by_visible_text(user.zip_code.length == 5 ? 'USA' : 'CANADA')
      debugger
      'done'
    end

    def submit_entry_form

    end
  end
end
