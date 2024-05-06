module LotteryBots
  class Telecharge < Base
    BASE_URL = 'https://rush.telecharge.com'.freeze

    DATE_TIME_FORMAT = '%A, %B %d, %Y at %l:%M%p'.freeze # e.g. 'Friday, May 03, 2024 at 3:00PM'

    def track_lotteries
      driver.get("#{BASE_URL}")

      login(admin_user)
      return if lotteries_closed?

      lottery_rows.map(&method(:track_lottery))
    ensure
      quit
    end

    private

    def login(login_user)
      wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

      login_input('email').send_keys(login_user.telecharge_account.email)
      login_input('password').send_keys(login_user.telecharge_account.password)

      submit_button = driver.find_element(By.CSS_SELECTOR, "button[type='submit']")
      submit_button.click
    end
  end
end
