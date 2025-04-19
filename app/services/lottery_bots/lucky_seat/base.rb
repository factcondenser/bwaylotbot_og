module LotteryBots
  module LuckySeat
    class Base < LotteryBots::Base
      BASE_URL = 'https://www.luckyseat.com'.freeze

      private

      def login(login_user)
        driver.get("#{BASE_URL}/account/login")

        wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

        login_input('email').send_keys(login_user.lucky_seat_account.email)
        login_input('password').send_keys(login_user.lucky_seat_account.password)

        submit_login_form
        verify_login
      end

      def login_input(name)
        driver.find_element(By.CSS_SELECTOR, "input[name='#{name}']")
      end

      def submit_login_form
        submit_button = driver.find_element(By.CSS_SELECTOR, "input[type='submit']")
        submit_button.click
      end

      def verify_login
        wait_for(expected.presence_of_element_located([By.XPATH, "//img[contains(@src, 'https://assets.luckyseat.com/site/img/icons/profile.svg')]"]))
      rescue StandardError => e
        raise e unless e.message.include?('TimeoutException')

        raise LoginError
      end

      def admin_user
        @admin_user ||= User.admin.sample
      end

      def ticket_limit
        @ticket_limit ||= info_text.match(/Ticket limit\n(\d+) per winner/).captures.first.to_i
      end

      def info_text
        @info_text ||= driver.find_element(By.CLASS_NAME, 'more-info__text').text
      end
    end
  end
end
