module LotteryBots
  module BroadwayDirect
    class EnterLotteriesForShow < Base
      def self.call(user:, show:, driver:)
        new(user:, show:, driver:).call
      end

      def initialize(user:, show:, driver:)
        @user = user
        @show = show
        @driver = driver

        super()
      end
      private_class_method :new

      def call
        driver.get("#{BASE_URL}/show/#{show.path}")

        dismiss_cookie_policy

        lottery_rows.each { |lottery_row| enter_lottery(lottery_row) }
      end

      private

      attr_reader :user, :show, :driver

      def dismiss_cookie_policy
        return if cookie_policy.get_attribute('aria-hidden') == 'true'

        dismiss_button = cookie_policy.find_element(By.CSS_SELECTOR, "button[aria-label='Decline all']")
        dismiss_button.click
      end

      def cookie_policy
        wait_for(expected.presence_of_element_located([By.ID, 'coiConsentBanner']))
      end

      def enter_lottery(lottery_row)
        entry_link = find_entry_link(lottery_row)
        return unless entry_link

        lottery_details = lottery_row.find_elements(By.TAG_NAME, 'td')
        lottery = materialize_lottery(lottery_details)
        return if LotteryEntry.exists?(lottery:, user:)

        tries(4) { entry_link.click }

        fill_and_submit_entry_form(lottery.ticket_limit)

        LotteryEntry.create!(lottery:, user:)
      rescue RecaptchaRequiresSolvingError
        nil
      end

      def find_entry_link(lottery_row)
        lottery_row.find_element(By.CLASS_NAME, 'enter-lottery-link')
      rescue StandardError => e
        raise e unless e.message.include?('NoSuchElementException')

        nil
      end

      def fill_and_submit_entry_form(ticket_limit)
        switch_to_entry_iframe
        driver.maximize_window
        click_and_verify_recaptcha_if_present

        fill_in_entry_inputs
        fill_in_entry_selects(ticket_limit)
        submit_entry_form
        verify_entry_success
        driver.switch_to.parent_frame
        close_entry_form_link.click
      end

      def switch_to_entry_iframe
        wait_for(expected.frame_to_be_available_and_switch_to_it([By.CLASS_NAME, 'fancybox-iframe']))
      end

      def fill_in_entry_inputs # rubocop:disable Metrics/AbcSize # It's easier to read this if it's not split up.
        wait_for(expected.presence_of_element_located([By.ID, 'dlslot_name_first']))

        inputs = find_entry_inputs
        inputs['dlslot_name_first'].send_keys(user.first_name)
        inputs['dlslot_name_last'].send_keys(user.last_name)
        inputs['dlslot_email'].send_keys(user.email)
        inputs['dlslot_dob_month'].send_keys(user.dob_month)
        inputs['dlslot_dob_day'].send_keys(user.dob_day)
        inputs['dlslot_dob_year'].send_keys(user.dob_year)
        inputs['dlslot_zip'].send_keys(user.zip_code)
        driver.execute_script("document.getElementById('dlslot_agree').style.zIndex = 1000")
        tries(4) { inputs['dlslot_agree'].click }
      end

      def find_entry_inputs
        driver.find_elements(By.TAG_NAME, 'input').index_by { |element| element.get_attribute(By.ID) }
      end

      def fill_in_entry_selects(ticket_limit)
        wait_for(expected.presence_of_element_located([By.ID, 'dlslot_ticket_qty']))

        selects = find_entry_selects
        Select.new(selects['dlslot_ticket_qty']).select_by_visible_text(ticket_limit.to_s)
        Select.new(selects['dlslot_country']).select_by_visible_text(user.zip_code.length == 5 ? 'USA' : 'CANADA')
      end

      def find_entry_selects
        driver.find_elements(By.TAG_NAME, 'select').index_by { |element| element.get_attribute(By.ID) }
      end

      def submit_entry_form
        submit_button = driver.find_element(By.CSS_SELECTOR, "input[type='submit']")
        submit_button.click
      end

      def verify_entry_success
        return if pause_for(expected_entry_success_header, WAIT_TIMEOUT_IN_SECONDS)

        # The user has not yet verified their email with Broadway Direct.
        wait_for(expected.presence_of_element_located([By.XPATH, '//h2[contains(text(), "You’re almost done!")]']))
      end

      def expected_entry_success_header
        expected.presence_of_element_located([By.XPATH, "//h3[contains(text(), 'Your lottery entry has been received!')]"])
      end

      def close_entry_form_link
        driver.find_element(By.CLASS_NAME, 'fancybox-close')
      end
    end
  end
end
