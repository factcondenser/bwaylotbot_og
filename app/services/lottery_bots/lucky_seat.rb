module LotteryBots
  class LuckySeat < Base # rubocop:disable Metrics/ClassLength # It's easier to read this if it's not split up.
    BASE_URL = 'https://www.luckyseat.com/dash'.freeze
    DATE_TIME_FORMAT = '%A, %B %e, %Y %l:%M %p'.freeze # e.g. 'Friday, March 9, 2024 7:00 PM'
    TIME_REGEX = /1?\d:[0-5]\d [AP]M/
    SUPPORTED_SHOWS = %w[book_of_mormon hadestown moulin_rouge spamalot].freeze

    def track_lotteries
      driver.get("#{BASE_URL}/shows/#{show.path}")

      login(admin_user)

      lottery_rows.map(&method(:track_lottery))
    ensure
      driver.quit
    end

    def enter_lotteries
      raise MissingUserError unless user&.lucky_seat_account

      driver.get("#{BASE_URL}/shows/#{show.path}")

      login(user)

      dismiss_cookie_policy
      fill_and_submit_form
      verify_entry_success
      record_lottery_entries
    rescue RecaptchaRequiresSolvingError
      nil
    ensure
      driver.quit
    end

    private

    def login(login_user)
      wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

      login_input('email').send_keys(login_user.lucky_seat_account.email)
      login_input('password').send_keys(login_user.lucky_seat_account.password)

      submit_button = driver.find_element(By.CSS_SELECTOR, "button[type='submit']")
      submit_button.click
    end

    def login_input(name)
      driver.find_element(By.CSS_SELECTOR, "input[name='#{name}']")
    end

    def admin_user
      @admin_user ||= User.admin.sample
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

    def materialize_lottery(show_time)
      Lottery.create_or_find_by!(show:, show_time:)
    end

    def build_lottery_info(show_time)
      closes_at = (show_time - 1.day).change(hour: next_closes_at.hour, min: next_closes_at.min)

      LotteryInfo.new(status: 'open', closes_at:, ticket_limit:, price_per_ticket:)
    end

    def parse_show_times(lottery_row)
      date, times = lottery_row.text.split("\n")
      times.scan(TIME_REGEX).map { |time| parse_show_time(date, time) }
    end

    def parse_show_time(date, time)
      Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime("#{date} #{time}", DATE_TIME_FORMAT) }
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

    def dismiss_cookie_policy
      return unless cookie_policy

      dismiss_button = cookie_policy.find_element(By.CLASS_NAME, 'dismissButton')
      dismiss_button.click
    end

    def cookie_policy
      @cookie_policy ||= pause_for(expected.presence_of_element_located([By.TAG_NAME, 'app-cookie-policy']))
    end

    def fill_and_submit_form
      select_all_lotteries
      select_number_of_tickets
      click_recaptcha_if_present
      # raise RecaptchaRequiresSolvingError if recaptcha_iframe

      click_submit_button
      click_confirm_and_submit_button
    end

    def select_all_lotteries
      select_all = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'selectAll']))

      action.move_to_element(select_all)
      tries(3) { select_all.click }
    end

    def select_number_of_tickets
      tickets = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'tickets']))

      action.move_to_element(tickets)
      buttons = tickets.find_elements(By.TAG_NAME, 'button')
      add_button = buttons.find { |button| button.text == 'add_circle_outline' }
      ticket_limit.times { tries(3) { add_button.click } }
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

    def click_submit_button
      submit_button = wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "button[type='submit']"]))

      action.move_to_element(submit_button)
      tries(3) { submit_button.click }
    end

    def click_confirm_and_submit_button
      confirm_and_submit_button = wait_for(expected.presence_of_element_located([By.XPATH, "// span[contains(text(), 'Confirm and Submit')]"]))

      tries(3) { confirm_and_submit_button.click }
    end

    def verify_entry_success
      wait_for(expected.presence_of_element_located([By.XPATH, "// h2[contains(text(), 'We have received your entry!')]"]))
    end

    def record_lottery_entries
      lotteries = lottery_rows.flat_map do |lottery_row|
        parse_show_times(lottery_row).map do |show_time|
          materialize_lottery(show_time)
        end
      end

      LotteryEntry.insert_all(lotteries.map { |lottery| {lottery_id: lottery.id, user_id: user.id} }) # rubocop:disable Rails/SkipsModelValidations
    end
  end
end
