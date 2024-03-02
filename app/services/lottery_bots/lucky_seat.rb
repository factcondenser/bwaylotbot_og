module LotteryBots
  class LuckySeat < Base
    BASE_URL = 'https://www.luckyseat.com/dash/shows/'.freeze

    def call
      driver.get("#{BASE_URL}#{show.path}")

      driver.quit
    end
  end
end
