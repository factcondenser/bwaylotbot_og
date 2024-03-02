module LotteryBots
  class Base
    TIMEOUT_IN_SECONDS = 30
    HEADFUL_USER_AGENT = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) ' \
                         'Chrome/122.0.0.0 Safari/537.36'.freeze

    class << self
      def for_show(show)
        new(show:)
      end
    end

    def initialize(show:)
      @show = show
    end
    private_class_method :new

    private

    attr_reader :show

    def driver
      @driver ||= Selenium::WebDriver.for(:chrome, options: driver_options)
    end

    def driver_options
      Selenium::WebDriver::Chrome::Options.new(
        args: [
          '--headless=new',
          "--user-agent=#{HEADFUL_USER_AGENT}"
        ]

        # TODO: try different options
        # options.add_experimental_option("excludeSwitches", ["enable-automation"])
        # options.add_experimental_option('useAutomationExtension', False)
        # options.add_argument("--disable-blink-features=AutomationControlled")

        # options.setExperimentalOption("useAutomationExtension", false); options.addArguments("--disable-blink-features=AutomationControlled");
      )
    end

    def wait
      @wait ||= Selenium::WebDriver::Wait.new(timeout: TIMEOUT_IN_SECONDS)
    end
  end
end
