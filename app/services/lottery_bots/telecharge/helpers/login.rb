module LotteryBots
  module Telecharge
    module Helpers
      class Login < LotteryBots::Telecharge::Base
        include FunctionalObject

        attr_internal :account, :driver

        def call
          driver.get(BASE_URL)

          switch_to_social_toaster_iframe

          open_login_provider_window
          switch_to_login_provider_window do
            send(:"#{account.provider}_fill_and_submit_login_form")
          end

          switch_to_social_toaster_iframe

          verify_login
        end

        private

        def switch_to_social_toaster_iframe
          wait_for(expected.frame_to_be_available_and_switch_to_it([By.ID, 'st-window']))
        end

        def open_login_provider_window
          num_windows = driver.window_handles.count
          raise TooManyWindowsError, "num_windows: #{num_windows}" if num_windows > 1

          login_button.click
          wait_for(expected.number_of_windows_to_be(num_windows + 1))
        end

        def switch_to_login_provider_window
          original_window = driver.current_window_handle
          new_window = driver.window_handles.find { |window_handle| window_handle != original_window }
          driver.switch_to.window(new_window)

          yield

          driver.switch_to.window(original_window)
        end

        def login_button
          id = "st_campaign_cta_signup_button_#{account.provider}"
          wait_for(expected.presence_of_element_located([By.ID, id]))
        end

        # *** BEGIN FACEBOOOK LOGIN ***

        def facebook_fill_and_submit_login_form
          login_input('email').send_keys(account.email)
          login_input('pass').send_keys(account.password)
          login_input('login').click

          submit_and_verify_facebook_two_step_verification_if_present

          facebook_continue_as_button.click
        end

        def submit_and_verify_facebook_two_step_verification_if_present
          return unless pause_for(expected_facebook_two_step_verification)

          pause_for(expected_facebook_continue_as_button, MANUAL_RECAPTCHA_PAUSE_TIMEOUT_IN_SECONDS) ||
            raise(FacebookTwoStepVerificationRequiresSolvingError)
        end

        def expected_facebook_two_step_verification
          expected.presence_of_element_located([By.XPATH, "//span[contains(text(), 'Enter the characters you see')]"])
        end

        def facebook_continue_as_button
          wait_for(expected_facebook_continue_as_button)
        rescue StandardError
          raise e unless e.message.include?('TimeoutException')

          raise FacebookLoginError
        end

        def expected_facebook_continue_as_button
          expected.element_to_be_clickable([By.CSS_SELECTOR, "div[role='button'][aria-label^='Continue as ']"])
        end

        # *** END FACEBOOOK LOGIN ***

        # *** BEGIN LINKEDIN LOGIN ***

        def linkedin_fill_and_submit_login_form
          login_input('session_key').send_keys(account.email)
          login_input('session_password').send_keys(account.password)
          linkedin_login_button.click
        end

        def linkedin_login_button
          driver.find_element(By.CSS_SELECTOR, "button[type='submit']")
        end

        # *** END LINKEDIN LOGIN ***

        ## *** BEGIN TWITTER LOGIN ***

        def twitter_fill_and_submit_login_form
          twitter_allow_social_toaster_button.click

          login_input('text').send_keys(account.username)

          twitter_next_button.click

          login_input('password').send_keys(account.password)

          twitter_login_button.click
        end

        def twitter_allow_social_toaster_button
          wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[id='allow']"]))
        end

        def twitter_next_button
          driver.find_element(By.XPATH, "//span[contains(text(), 'Next')]")
        end

        def twitter_login_button
          driver.find_element(By.XPATH, "//span[contains(text(), 'Log in')]")
        end

        ## *** END TWITTER LOGIN ***

        def login_input(name)
          wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='#{name}']"]))
        end

        def verify_login
          wait_for(expected.presence_of_element_located([By.XPATH, "//a[@href=\"#{LOTTERY_PAGE_PATH}\"]"]))
        rescue StandardError
          raise e unless e.message.include?('TimeoutException')

          raise LoginError
        end
      end
    end
  end
end
