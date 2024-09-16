module LotteryBots
  module Telecharge
    module Common
      include ::Drivable

      BASE_URL = 'https://rush.telecharge.com'.freeze
      LOTTERY_PAGE_PATH = '/st/lottery_select/?key=BROADWAY&source=iframe'.freeze
      LOTTERY_PAGE_URL = "https://my.socialtoaster.com#{LOTTERY_PAGE_PATH}".freeze
      LOTTERY_ENTERED_REGEX = /lottery entered/i
      DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'

      private

      def login(login_user)
        switch_to_social_toaster_iframe

        switch_to_login_provider_window(login_user) do
          wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

          login_input('email').send_keys(login_user.telecharge_account.email)
          login_input('pass').send_keys(login_user.telecharge_account.password)
          login_input('login').click

          begin
            continue_button_wrapper = wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "div[role='button']:not([aria-disabled='true'])"]))
          rescue StandardError => e
            # TODO: figure out a way to recover from this link not showing up
            debugger
            # driver.get(LOTTERY_PAGE_URL)
          end
          continue_button = continue_button_wrapper.find_element(By.XPATH, "//span[contains(text(), 'Continue as ')]")
          continue_button.click
        end

        switch_to_social_toaster_iframe

        wait_for(expected.presence_of_element_located([By.XPATH, "//a[@href=\"#{LOTTERY_PAGE_PATH}\"]"]))
      rescue StandardError
        debugger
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

      def fill_and_submit_login_form(login_user)
        wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

        login_input('email').send_keys(login_user.telecharge_account.email)
        login_input('pass').send_keys(login_user.telecharge_account.password)
        login_input('login').click
      end

      def login_input(name)
        driver.find_element(By.CSS_SELECTOR, "input[name='#{name}']")
      end

      def click_continue_as_button
        continue_button = wait_for(expected.presence_of_element_located([By.XPATH, "//span[contains(text(), 'Continue as ')]"]))
        continue_button.click
      end

      def admin_user
        @admin_user ||= User.admin.sample
      end

      def lottery_rows
        return @lottery_rows if defined?(@lottery_rows)

        lottery_events_block = wait_for(expected.presence_of_element_located([By.ID, 'lottery_block_events']))

        @lottery_rows = lottery_events_block.find_elements(By.CLASS_NAME, 'lottery_show')
      end

      def materialize_lottery(lottery_row)
        show = fetch_show(lottery_row)
        show_time = parse_show_time(lottery_row)

        Lottery.unscoped.create_or_find_by!(show:, show_time:)
      end

      def fetch_show(lottery_row)
        name = parse_show_name(lottery_row)
        Show.find_by!(name:)
      rescue ActiveRecord::RecordNotFound
        raise MissingShowError, "Show not found: #{name}"
      end

      def parse_show_name(lottery_row)
        lottery_popup = open_lottery_popup(lottery_row)
        show_name = lottery_popup.find_element(By.CLASS_NAME, 'lottery-title').text.strip
        close_lottery_popup(lottery_popup)

        show_name
      end

      def parse_show_time(lottery_row)
        show_time = lottery_row.find_element(By.CLASS_NAME, 'lottery_show_date').text.strip

        begin
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.strptime(show_time, DATE_TIME_FORMAT) }
        rescue ArgumentError
          Time.use_zone(Constants::EASTERN_TIME_ZONE) { Time.zone.parse(show_time) }
        end
      end

      def open_lottery_popup(lottery_row)
        tries(4) { lottery_row.find_element(By.CLASS_NAME, 'lottery_show_description').find_element(By.TAG_NAME, 'a').click }
        wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'lottery-popup']))
      end

      def close_lottery_popup(lottery_popup)
        tries(4) { lottery_popup.find_element(By.CLASS_NAME, 'mfp-close').click }
      end
    end
  end
end
