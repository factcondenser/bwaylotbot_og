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
      lottery.track!(lottery_info:)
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

    def enter_lottery(lottery_row)
      entry_link = find_entry_link(lottery_row)
      return unless entry_link

      lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
      lottery = materialize_lottery(lottery_details)
      return if LotteryEntry.exists?(lottery:, user:)

      tries(3) { entry_link.click }

      ticket_limit = parse_ticket_limit(lottery_details)
      fill_and_submit_entry_form(ticket_limit)

      LotteryEntry.create!(lottery:, user:)
    rescue RecaptchaRequiresSolvingError
      nil
    end

    def find_entry_link(lottery_row)
      lottery_row.find_element(By.CLASS_NAME, 'enter-lottery-link')
    rescue StandardError => e
      raise e unless e.message.include?('NoSuchElementException')

      nil
    end

    def fill_and_submit_entry_form(ticket_limit)
      switch_to_entry_iframe
      driver.maximize_window
      click_recaptcha_if_present
      # raise RecaptchaRequiresSolvingError if recaptcha_iframe

      fill_in_entry_inputs
      fill_in_entry_selects(ticket_limit)
      submit_entry_form
      verify_entry_success
      driver.switch_to.parent_frame
      close_entry_form_link.click
    end

    def switch_to_entry_iframe
      wait_for(expected.frame_to_be_available_and_switch_to_it([By.CLASS_NAME, 'fancybox-iframe']))
    end

    def click_recaptcha_if_present
      return unless recaptcha_iframe

      checkbox = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checkmark']))

      driver.execute_script("els = document.getElementsByClassName('recaptcha-checkbox-checkmark');")
      driver.execute_script('for(let el of els) { el.style.zIndex = 1000; }')

      tries(3) { checkbox.click }
      debugger # TODO: solve the reCAPTCHA
      driver.switch_to.parent_frame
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
      driver.execute_script("document.getElementById('dlslot_agree').style.zIndex = 1000")
      tries(3) { inputs['dlslot_agree'].click }
    end

    def find_entry_inputs
      driver.find_elements(By.TAG_NAME, 'input').index_by { |element| element.get_attribute(By.ID) }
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
      submit_button = driver.find_element(By.CSS_SELECTOR, "input[type='submit']")
      submit_button.click
    end

    def verify_entry_success
      wait_for(expected.presence_of_element_located([By.XPATH, "// h3[contains(text(), 'Your lottery entry has been received!')]"]))
    rescue StandardError => e
      # TODO: figure out how to make this work (case where user has not yet verified email with Broadway Direct)
      raise e unless e.message.include?('TimeoutException')

      debugger
      # tmp = driver.find_element(By.XPATH, '// h2[contains(text(), "YOU’RE ALMOST DONE!")]')
      wait_for(expected.presence_of_element_located([By.XPATH, '// h2[contains(text(), "YOU’RE ALMOST DONE!")]']))
    end

    def close_entry_form_link
      driver.find_element(By.CLASS_NAME, 'fancybox-close')
    end
  end
end
