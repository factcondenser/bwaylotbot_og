module LotteryBots
  module LuckySeat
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
        driver.get("#{BASE_URL}/shows/#{show.path}")

        fill_and_submit_entry_form
        record_lottery_entries
      rescue RecaptchaRequiresSolvingError
        nil
      end

      private

      attr_reader :user, :show, :driver

      def fill_and_submit_entry_form
        select_all_lotteries
        select_number_of_tickets
        click_and_verify_recaptcha_if_present

        click_submit_button
        click_confirm_and_submit_button
        verify_entry_success
      end

      def select_all_lotteries
        select_all = wait_for(expected.presence_of_element_located([By.CSS_SELECTOR, "input[type='button'][value='Select All']"]))
        select_all.click
      end

      def select_number_of_tickets
        add_button = driver.find_element(By.CLASS_NAME, 'form-number-plus')

        scroll_to_element(add_button)
        ticket_limit.times { tries(2) { add_button.click } }
      end

      def click_submit_button
        submit_button = driver.find_element(By.XPATH, "//button[contains(text(), 'Submit Entry')]")

        scroll_to_element(submit_button)
        tries(2) { submit_button.click }
      end

      def click_confirm_and_submit_button
        confirm_and_submit_button = wait_for(expected.presence_of_element_located([By.XPATH, "//a[contains(text(), 'Confirm & Submit')]"]))

        scroll_to_element(confirm_and_submit_button)
        tries(2) { confirm_and_submit_button.click }
      end

      def verify_entry_success
        wait_for(expected.presence_of_element_located([By.XPATH, "//p[contains(text(), 'received your entry.')]"]))
      end

      def record_lottery_entries
        lottery_ids = show.lotteries.open.pluck(:id)

        LotteryEntry.insert_all(lottery_ids.map { |lottery_id| {lottery_id:, user_id: user.id} }) # rubocop:disable Rails/SkipsModelValidations
      end
    end
  end
end
