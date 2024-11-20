module LotteryBots
  module LuckySeat
    class EnterLotteriesForShow
      include Common

      def self.call(user:, show:, driver:)
        new(user:, show:, driver:).call
      end

      def initialize(user:, show:, driver:)
        @user = user
        @show = show
        @driver = driver
      end
      private_class_method :new

      def call
        driver.get("#{BASE_URL}/shows/#{show.path}")

        fill_and_submit_entry_form
        record_lottery_entries
      rescue RecaptchaRequiresSolvingError
        nil
      end

      private

      attr_reader :user, :show, :driver

      def fill_and_submit_entry_form
        dismiss_cookie_policy
        select_all_lotteries
        select_number_of_tickets
        click_and_verify_recaptcha_if_present

        click_submit_button
        click_confirm_and_submit_button
        verify_entry_success
      end

      def dismiss_cookie_policy
        dismiss_button = find_cookie_policy_dismiss_button
        return unless dismiss_button

        tries(4) { dismiss_button.click }
      end

      def find_cookie_policy_dismiss_button
        cookie_policy&.find_element(By.CLASS_NAME, 'dismissButton')
      rescue StandardError => e
        raise e unless e.message.include?('NoSuchElementException')

        nil
      end

      def cookie_policy
        pause_for(expected.presence_of_element_located([By.TAG_NAME, 'app-cookie-policy']))
      end

      def select_all_lotteries
        select_all = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'selectAll']))

        scroll_to_element(select_all) # action.scroll_to_element(select_all)
        tries(2) { select_all.click }
      end

      def select_number_of_tickets
        tickets = wait_for(expected.presence_of_element_located([By.CLASS_NAME, 'tickets']))
        buttons = tickets.find_elements(By.TAG_NAME, 'button')
        add_button = buttons.find { |button| button.text == 'add_circle_outline' }

        scroll_to_element(add_button) # action.scroll_to_element(tickets)
        ticket_limit.times { tries(2) { add_button.click } }
      end

      def click_submit_button
        submit_button = wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "button[type='submit']"]))

        scroll_to_element(submit_button) # action.scroll_to_element(submit_button)
        tries(2) { submit_button.click }
      end

      def click_confirm_and_submit_button
        confirm_and_submit_button = wait_for(expected.presence_of_element_located([By.XPATH, "//span[contains(text(), 'Confirm and Submit')]"]))

        tries(4) { confirm_and_submit_button.click }
      end

      def verify_entry_success
        wait_for(expected.presence_of_element_located([By.XPATH, "//h2[contains(text(), 'We have received your entry!')]"]))
      end

      def record_lottery_entries
        lottery_ids = show.lotteries.open.pluck(:id)

        LotteryEntry.insert_all(lottery_ids.map { |lottery_id| {lottery_id:, user_id: user.id} }) # rubocop:disable Rails/SkipsModelValidations
      end
    end
  end
end
