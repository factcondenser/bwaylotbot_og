module LotteryBots
  class Telecharge < Base
    BASE_URL = 'https://rush.telecharge.com'.freeze
    LOTTERY_PAGE_PATH = '/st/lottery_select/?key=BROADWAY&source=iframe'.freeze
    LOTTERY_PAGE_URL = "https://my.socialtoaster.com#{LOTTERY_PAGE_PATH}".freeze
    DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'
    LOTTERIES_CLOSED_REGEX = /check back/

    def track_lotteries
      driver.get(BASE_URL)

      login(admin_user)

      driver.get(LOTTERY_PAGE_URL)
      return if lotteries_closed?

      lottery_rows.map(&method(:track_lottery))
    ensure
      quit
    end

    private

    def login(login_user)
      switch_to_social_toaster_iframe

      switch_to_login_provider_window(login_user) do
        wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

        login_input('email').send_keys(login_user.telecharge_account.email)
        login_input('pass').send_keys(login_user.telecharge_account.password)
        login_input('login').click

        continue_button = wait_for(expected.presence_of_element_located([By.XPATH, "// span[contains(text(), 'Continue as ')]"]))
        continue_button.click
      end

      switch_to_social_toaster_iframe
      wait_for(expected.presence_of_element_located([By.XPATH, "//a[@href=\"#{LOTTERY_PAGE_PATH}\"]"]))
    end

    def switch_to_social_toaster_iframe
      wait_for(expected.frame_to_be_available_and_switch_to_it([By.ID, 'st-window']))
    end

    def switch_to_login_provider_window(login_user)
      original_window = driver.current_window_handle
      num_windows = driver.window_handles.count # TODO: maybe raise error if driver.window_handles.count != 1

      login_button(login_user).click
      wait_for(expected.number_of_windows_to_be(num_windows + 1))

      new_window = driver.window_handles.find { |window_handle| window_handle != original_window }
      driver.switch_to.window(new_window)

      yield

      driver.switch_to.window(original_window)
    end

    def login_button(login_user)
      id = "st_campaign_cta_signup_button_#{login_user.telecharge_account.provider}"
      wait_for(expected.presence_of_element_located([By.ID, id]))
    end

    def login_input(name)
      driver.find_element(By.CSS_SELECTOR, "input[name='#{name}']")
    end

    def admin_user
      @admin_user ||= User.admin.sample
    end

    # TODO: implement this
    def lotteries_closed?
      debugger
      false
      # wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'rowHeader']))

      # row_headers = driver.find_elements(By.CLASS_NAME, 'rowHeader')
      # row_headers.first.text.match?(LOTTERIES_CLOSED_REGEX)
    end

    def lottery_rows
      return @lottery_rows if defined?(@lottery_rows)

      wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lottery_show']))

      @lottery_rows = driver.find_elements(By.CLASS_NAME, 'lottery_show')
    end

    def track_lottery(lottery_row)
      debugger

      parse_show_times(lottery_row).each do |show_time|
        lottery = materialize_lottery(show_time)
        lottery_info = build_lottery_info(show_time)
        lottery.track!(lottery_info:)
      end
    end

    def materialize_lottery(show_time)
      Lottery.unscoped.create_or_find_by!(show:, show_time:)
    end

    def build_lottery_info(show_time)
      closes_at = (show_time - 1.day).change(hour: next_closes_at.hour, min: next_closes_at.min)

      LotteryInfo.new(status: LotteryInfo.statuses.fetch(:open), closes_at:, ticket_limit:, price_per_ticket:)
    end
  end
end


price_per_ticket_cents:
ticket_limit:
status: LotteryInfo.statuses.fetch(:open),
closes_at:

Phone number entry field for texts!
