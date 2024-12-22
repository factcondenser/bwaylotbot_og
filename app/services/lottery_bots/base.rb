module LotteryBots
  class Base
    require 'pycall/import'

    extend PyCall::Import

    pyfrom 'selenium.webdriver.common.action_chains', import: :ActionChains
    pyfrom 'selenium.webdriver.remote.webdriver', import: :By
    pyfrom 'selenium.webdriver.support.ui', import: :Select
    pyfrom 'selenium.webdriver.support.wait', import: :WebDriverWait

    PAUSE_TIMEOUT_IN_SECONDS = 1
    WAIT_TIMEOUT_IN_SECONDS = 10
    SCROLL_TO_ELEMENT_SLEEP_SECONDS = 1
    MANUAL_RECAPTCHA_PAUSE_TIMEOUT_IN_SECONDS = 1
    # MANUAL_RECAPTCHA_PAUSE_TIMEOUT_IN_SECONDS = 30.minutes.to_i

    private

    def driver
      @driver ||= uc.Chrome.new(user_multi_procs: true)
    end

    # from selenium import webdriver
    # from selenium.webdriver.chrome.options import Options
    # chrome_options = Options()
    # chrome_options.add_argument("--disable-extensions")
    # driver = webdriver.Chrome(chrome_options=chrome_options)

    # chrome_options = Options()
    # chrome_options.binary_location = ENV.fetch('GOOGLE_CHROME_BIN', nil)
    # chrome_options.add_argument('--disable-gpu')
    # chrome_options.add_argument('--no-sandbox')
    # driver = webdriver.Chrome(executable_path = ENV.fetch('CHROMEDRIVER_PATH', nil), chrome_options = chrome_options)

    def uc
      PyCall.import_module('undetected_chromedriver')
    end

    def quit
      driver.quit if defined?(@driver)
    end

    def click_and_verify_recaptcha_if_present
      return unless pause_for(expected_recaptcha_iframe)

      click_recaptcha
      verify_recaptcha
      driver.switch_to.parent_frame
    end

    def expected_recaptcha_iframe
      expected.frame_to_be_available_and_switch_to_it([By.CSS_SELECTOR, "iframe[title='reCAPTCHA']"])
    end

    def click_recaptcha
      checkbox = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checkmark']))

      driver.execute_script("els = document.getElementsByClassName('recaptcha-checkbox-checkmark');")
      driver.execute_script('for(let el of els) { el.style.zIndex = 1000; }')
      scroll_to_element(checkbox)

      tries(2) { checkbox.click }
    end

    def verify_recaptcha
      # TODO: Auto-solve reCAPTCHA instead of doing this.
      pause_for(expected_recaptcha_checkmark, MANUAL_RECAPTCHA_PAUSE_TIMEOUT_IN_SECONDS) || raise(RecaptchaRequiresSolvingError)
    end

    def expected_recaptcha_checkmark
      expected.presence_of_element_located([By.CLASS_NAME, 'recaptcha-checkbox-checked'])
    end

    def scroll_to_element(element)
      # TODO: (once it's fixed) replace with `action.scroll_to_element(element)`
      driver.execute_script("arguments[0].scrollIntoView({behavior: 'auto', block: 'center', inline: 'center'});", element)
      sleep SCROLL_TO_ELEMENT_SLEEP_SECONDS
    end

    def tries(num)
      num.times do |i|
        yield
        break
      rescue StandardError => e
        raise e if i == (num - 1)

        sleep 2**i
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
