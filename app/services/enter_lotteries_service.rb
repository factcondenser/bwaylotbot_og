class EnterLotteriesService
  def initialize(user:)
    @user = user
  end

  def call
    user.shows.each { |show| LotteryBot.for(user:, show:, driver:).call }
    driver.quit
  end

  private

  attr_reader :user

  def driver
    @driver ||= uc.Chrome.new
    # @driver ||= Selenium::WebDriver.for(:chrome, options: driver_options)
  end

  def uc
    PyCall.import_module('undetected_chromedriver')
  end

  # def driver_options
  #   Selenium::WebDriver::Chrome::Options.new(
  #     args: [
  #       '--headless=new',
  #       "--user-agent=#{HEADFUL_USER_AGENT}"
  #       # '--disable-blink-features=AutomationControlled'
  #     ]
  #   )
  #   # options.add_option('useAutomationExtension', false)
  #   # options.exclude_switches << 'enable-automation'
  #   # options
  # end
end
