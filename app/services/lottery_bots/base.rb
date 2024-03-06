require 'pycall/import'

module LotteryBots
  class Base
    extend PyCall::Import

    pyfrom 'selenium.webdriver.remote.webdriver', import: :By
    pyfrom 'selenium.webdriver.support.ui', import: :Select
    pyfrom 'selenium.webdriver.support.wait', import: :WebDriverWait

    TIMEOUT_IN_SECONDS = 20

    def initialize(show:, user: nil)
      @show = show
      @user = user
    end

    private

    attr_reader :show, :user

    def driver
      @driver ||= uc.Chrome.new
    end

    def wait
      @wait ||= WebDriverWait.new(driver, timeout: TIMEOUT_IN_SECONDS)
    end

    def expected
      @expected ||= PyCall.import_module('selenium.webdriver.support.expected_conditions')
    end

    def uc
      PyCall.import_module('undetected_chromedriver')
    end
  end
end
