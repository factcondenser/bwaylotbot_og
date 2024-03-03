module LotteryBots
  class LuckySeat < Base
    BASE_URL = 'https://www.luckyseat.com/dash/shows/'.freeze
    SUPPORTED_SHOWS = %w[book_of_mormon hadestown moulin_rouge spamalot].freeze

    def call
      driver.get("#{BASE_URL}#{show.path}")

      driver.quit
    end
  end
end
