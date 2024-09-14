module LotteryBots
  module Telecharge
    module Common
      include ::Drivable

      BASE_URL = 'https://rush.telecharge.com'.freeze
      LOTTERY_PAGE_PATH = '/st/lottery_select/?key=BROADWAY&source=iframe'.freeze
      LOTTERY_PAGE_URL = "https://my.socialtoaster.com#{LOTTERY_PAGE_PATH}".freeze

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
        begin
          wait_for(expected.presence_of_element_located([By.XPATH, "//a[@href=\"#{LOTTERY_PAGE_PATH}\"]"]))
        rescue StandardError => e
          # TODO: figure out a way to recover from this link not showing up
          debugger
        end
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
    end
  end
end
