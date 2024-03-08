module LotteryBots
  class BroadwayDirect < Base # rubocop:disable Metrics/ClassLength # It's easier to read this if it's not split up.
    BASE_URL = 'https://lottery.broadwaydirect.com'.freeze
    DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'
    SUPPORTED_SHOWS = %w[aladdin mj six sweeney_todd lion_king wicked].freeze

    def track_lotteries
      driver.get("#{BASE_URL}/show/#{show.path}")

      lottery_rows.map(&method(:track_lottery))
    ensure
      driver.quit
    end

    def enter_lotteries
      raise MissingUserError unless user

      driver.get("#{BASE_URL}/show/#{show.path}")

      lottery_rows.map { |lottery_row| enter_lottery(lottery_row) }
    ensure
      driver.quit
    end

    private

    def lottery_rows
      wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lotteries-row']))

      driver.find_elements(By.CLASS_NAME, 'lotteries-row')
    end

    def track_lottery(lottery_row)
      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
      lottery = materialize_lottery(lottery_details)
      lottery_info = build_lottery_info(lottery_details)
      return unless lottery_will_change?(lottery, lottery_info)

      ActiveRecord::Base.transaction do
        lottery.lottery_info&.discard!
        lottery.lottery_infos << lottery_info
      end
    end

    def materialize_lottery(lottery_details)
      show_time = parse_show_time(lottery_details)
      Lottery.create_or_find_by!(show:, show_time:)
    end

    def build_lottery_info(lottery_details)
      status, opens_at, closes_at = parse_status(lottery_details)
      ticket_limit = parse_ticket_limit(lottery_details)
      price_per_ticket = parse_price_per_ticket(lottery_details)

      LotteryInfo.new(status:, opens_at:, closes_at:, ticket_limit:, price_per_ticket:)
    end

    def lottery_will_change?(lottery, lottery_info)
      (lottery.status != lottery_info.status) ||
        (lottery.opens_at != lottery_info.opens_at) ||
        (lottery.closes_at != lottery_info.closes_at) ||
        (lottery.ticket_limit != lottery_info.ticket_limit) ||
        (lottery.price_per_ticket != lottery_info.price_per_ticket)
    end

    def parse_show_time(lottery_details)
      show_time_text = lottery_details[0].text.strip
      Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(show_time_text, DATE_TIME_FORMAT) }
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
        Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.parse(opens_at) }
      end
    end

    def parse_closes_at(string)
      closes_at = string.delete_prefix('Active/ Closes ').gsub(' at ', ' ')

      begin
        Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(closes_at, DATE_TIME_FORMAT) }
      rescue ArgumentError
        Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.parse(closes_at) }
      end
    end

    def parse_ticket_limit(lottery_details)
      lottery_details[2].text.strip.to_i
    end

    def parse_price_per_ticket(lottery_details)
      lottery_details[3].text.strip.to_money
    end

    def enter_lottery(lottery_row)
      entry_link = find_entry_link(lottery_row)
      return unless entry_link

      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
      lottery = materialize_lottery(lottery_details)
      return if LotteryEntry.exists?(lottery:, user:)

      entry_link.click

      ticket_limit = parse_ticket_limit(lottery_details)
      fill_and_submit_entry_form(ticket_limit)

      LotteryEntry.create!(lottery:, user:)
    end

    def find_entry_link(lottery_row)
      lottery_row.find_element(By.CLASS_NAME, 'enter-lottery-link')
    rescue StandardError => e
      raise e unless e.message.include?('NoSuchElementException')

      nil
    end

    def fill_and_submit_entry_form(ticket_limit)
      driver.switch_to.frame(entry_iframe)

      fill_in_entry_inputs
      fill_in_entry_selects(ticket_limit)
      submit_entry_form
      verify_entry_success
    end

    def entry_iframe
      @entry_iframe |= wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'fancybox-iframe']))
    end

    def fill_in_entry_inputs # rubocop:disable Metrics/AbcSize # It's easier to read this if it's not split up.
      wait_for(expected.presence_of_element_located([By.ID, 'dlslot_name_first']))

      inputs = find_entry_inputs
      inputs['dlslot_name_first'].send_keys(user.first_name)
      inputs['dlslot_name_last'].send_keys(user.last_name)
      inputs['dlslot_email'].send_keys(user.email)
      inputs['dlslot_dob_month'].send_keys(user.dob_month)
      inputs['dlslot_dob_day'].send_keys(user.dob_day)
      inputs['dlslot_dob_year'].send_keys(user.dob_year)
      inputs['dlslot_zip'].send_keys(user.zip_code)
      ensure_agree_input_is_clickable
      tries(3) { inputs['dlslot_agree'].click }
    end

    def find_entry_inputs
      driver.find_elements(By.TAG_NAME, 'input').index_by { |element| element.get_attribute(By.ID) }
    end

    def ensure_agree_input_is_clickable
      driver.maximize_window
      driver.execute_script("document.getElementById('dlslot_agree').style.zIndex = 1000")
    end

    def fill_in_entry_selects(ticket_limit)
      wait_for(expected.presence_of_element_located([By.ID, 'dlslot_ticket_qty']))

      selects = find_entry_selects
      Select.new(selects['dlslot_ticket_qty']).select_by_visible_text(ticket_limit.to_s)
      Select.new(selects['dlslot_country']).select_by_visible_text(user.zip_code.length == 5 ? 'USA' : 'CANADA')
    end

    def find_entry_selects
      driver.find_elements(By.TAG_NAME, 'select').index_by { |element| element.get_attribute(By.ID) }
    end

    def submit_entry_form
      click_recaptcha_if_present
      submit_button = driver.find_element(By.CSS_SELECTOR, "input[type='submit']")
      submit_button.click
    end

    def click_recaptcha_if_present
      return unless recaptcha_iframe

      driver.switch_to.frame(recaptcha_iframe)

      checkbox = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checkmark']))
      debugger
      checkbox.click

      driver.switch_to(entry_iframe) # TODO: verify that entry_iframe is still discoverable even though we've gone one level deeper.
    end

    def recaptcha_iframe
      @recaptcha_iframe ||= pause_for(expected.presence_of_element_located([By.CSS_SELECTOR, "iframe[title='reCAPTCHA']"]))
    end

    def verify_entry_success
      wait_for(expected.presence_of_element_located([By.XPATH, "// h3[contains(text(), 'Your lottery entry has been received!')]"]))
    end
  end
end
