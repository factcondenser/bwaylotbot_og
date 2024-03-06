module LotteryBots
  class LuckySeat < Base
    BASE_URL = 'https://www.luckyseat.com/dash'.freeze
    SUPPORTED_SHOWS = %w[book_of_mormon hadestown moulin_rouge spamalot].freeze

    def track_lotteries
      driver.get("#{BASE_URL}/shows/#{show.path}")

      login
      debugger
    ensure
      driver.quit
    end

    def enter_lotteries(user:)
      driver.get("#{BASE_URL}/shows/#{show.path}")

      debugger
    ensure
      driver.quit
    end

    private

    def login
      wait.until(expected.presence_of_element_located([By.CSS_SELECTOR, "input[name='email']"]))

      login_input('email').send_keys(admin_user.lucky_seat_account.email)
      login_input('password').send_keys(admin_user.lucky_seat_account.password)

      submit_button = driver.find_element(By.CSS_SELECTOR, "button[type='submit']")
      submit_button.click
    end

    def login_input(name)
      driver.find_element(By.CSS_SELECTOR, "input[name='#{name}']")
    end

    def admin_user
      @admin_user ||= User.admin.sample
    end
  end
end
