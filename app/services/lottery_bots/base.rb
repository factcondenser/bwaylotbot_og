require 'pycall/import'

module LotteryBots
  class Base
    extend PyCall::Import

    pyfrom 'selenium.webdriver.remote.webdriver', import: :By
    pyfrom 'selenium.webdriver.support.wait', import: :WebDriverWait

    TIMEOUT_IN_SECONDS = 30
    HEADFUL_USER_AGENT = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) ' \
                         'Chrome/122.0.0.0 Safari/537.36'.freeze

    def initialize(user:, show:, driver:)
      @user = user
      @show = show
      @driver = driver
    end

    private

    attr_reader :user, :show, :driver

    def wait
      @wait ||= WebDriverWait.new(driver, timeout: TIMEOUT_IN_SECONDS)
      # @wait ||= Selenium::WebDriver::Wait.new(timeout: TIMEOUT_IN_SECONDS)
    end

    def expected
      @expected ||= PyCall.import_module('selenium.webdriver.support.expected_conditions')
    end
  end
end
