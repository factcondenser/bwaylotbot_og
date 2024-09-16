module LotteryBots
  module LuckySeat
    module Common
      include ::Drivable

      BASE_URL = 'https://www.luckyseat.com'.freeze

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

      def ticket_limit
        @ticket_limit ||= info_texts['TICKET LIMIT'].to_i
      end

      def info_texts
        @info_texts ||= driver.find_elements(By.CLASS_NAME, 'row').map(&:text)
                              .each_with_object({}) do |text, hsh|
                                key, val = text.split("\n")
                                hsh[key] = val
                              end
      end
    end
  end
end
