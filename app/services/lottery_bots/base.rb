require 'pycall/import'

module LotteryBots
  class Base
    extend PyCall::Import

    pyfrom 'selenium.webdriver.common.action_chains', import: :ActionChains
    pyfrom 'selenium.webdriver.remote.webdriver', import: :By
    pyfrom 'selenium.webdriver.support.ui', import: :Select
    pyfrom 'selenium.webdriver.support.wait', import: :WebDriverWait

    PAUSE_TIMEOUT_IN_SECONDS = 1
    WAIT_TIMEOUT_IN_SECONDS = 10
    RECAPTCHA_SOLVE_TIMEOUT_IN_SECONDS = 30.minutes.to_i

    def initialize(show:, user: nil)
      @show = show
      @user = user
    end

    private

    attr_reader :show, :user

    def driver
      @driver ||= uc.Chrome.new
    end

    def uc
      PyCall.import_module('undetected_chromedriver')
    end

    def quit
      driver.quit
    rescue StandardError
      nil
    end

    def click_recaptcha_if_present
      return unless recaptcha_iframe

      checkbox = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checkmark']))

      driver.execute_script("els = document.getElementsByClassName('recaptcha-checkbox-checkmark');")
      driver.execute_script('for(let el of els) { el.style.zIndex = 1000; }')

      tries(3) { checkbox.click }

      checked_checkbox = pause_for(expected_recaptcha_checkmark)
      # raise RecaptchaRequiresSolvingError unless checked_checkbox

      wait_for(expected_recaptcha_checkmark, RECAPTCHA_SOLVE_TIMEOUT_IN_SECONDS) unless checked_checkbox # TODO: solve reCAPTCHA

      driver.switch_to.parent_frame
    end

    def recaptcha_iframe
      pause_for(expected.frame_to_be_available_and_switch_to_it([By.CSS_SELECTOR, "iframe[title='reCAPTCHA']"]))
    end

    def expected_recaptcha_checkmark
      expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checked'])
    end

    def tries(num)
      num.times do |i|
        yield
        break
      rescue StandardError => e
        raise e if i == (num - 1)

        sleep 1
      end
    end

    def action
      @action ||= ActionChains.new(driver)
    end

    def pause_for(expectation, seconds = nil)
      return pause.until(expectation) unless seconds

      WebDriverWait.new(driver, timeout: seconds).until(expectation)
    rescue StandardError => e
      raise e unless e.message.include?('TimeoutException')

      nil
    end

    def pause
      @pause ||= WebDriverWait.new(driver, timeout: PAUSE_TIMEOUT_IN_SECONDS)
    end

    def wait_for(expectation, seconds = nil)
      return wait.until(expectation) unless seconds

      WebDriverWait.new(driver, timeout: seconds).until(expectation)
    end

    def wait
      @wait ||= WebDriverWait.new(driver, timeout: WAIT_TIMEOUT_IN_SECONDS)
    end

    def expected
      @expected ||= PyCall.import_module('selenium.webdriver.support.expected_conditions')
    end
  end
end
