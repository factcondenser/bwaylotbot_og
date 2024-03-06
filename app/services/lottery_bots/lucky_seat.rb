module LotteryBots
  class LuckySeat < Base
    BASE_URL = 'https://www.luckyseat.com/dash'.freeze
    SUPPORTED_SHOWS = %w[book_of_mormon hadestown moulin_rouge spamalot].freeze

    def track_lotteries
      driver.get("#{BASE_URL}/shows/#{show.path}")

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

    def admin_user
      @admin_user ||= User.admin.sample
    end
  end
end
