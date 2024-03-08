require 'pycall/import'

module LotteryBots
  class Base
    extend PyCall::Import

    pyfrom 'selenium.webdriver.remote.webdriver', import: :By
    pyfrom 'selenium.webdriver.support.ui', import: :Select
    pyfrom 'selenium.webdriver.support.wait', import: :WebDriverWait

    PAUSE_TIMEOUT_IN_SECONDS = 3
    WAIT_TIMEOUT_IN_SECONDS = 20

    def initialize(show:, user: nil)
      @show = show
      @user = user
    end

    private

    attr_reader :show, :user

    def driver
      @driver ||= uc.Chrome.new
    end

    def tries(num)
      num.times do |i|
        yield
      rescue StandardError => e
        raise e if i == num

        sleep 1
      end
    end

    def pause_for(expectation)
      pause.until(expectation)
    rescue StandardError => e
      raise e unless e.message.include?('TimeoutException')

      nil
    end

    def pause
      @pause ||= WebDriverWait.new(driver, timeout: PAUSE_TIMEOUT_IN_SECONDS)
    end

    def wait_for(expectation)
      wait.until(expectation)
    end

    def wait
      @wait ||= WebDriverWait.new(driver, timeout: WAIT_TIMEOUT_IN_SECONDS)
    end

    def expected
      @expected ||= PyCall.import_module('selenium.webdriver.support.expected_conditions')
    end

    def uc
      PyCall.import_module('undetected_chromedriver')
    end
  end
end
