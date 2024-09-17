module LotteryBots
  module Telecharge
    class EnterLotteries
      include Common

      def self.call(user:)
        new(user:).call
      end

      def initialize(user:)
        @user = user
      end
      private_class_method :new

      def call
        return unless user.telecharge_accounts.any?
        return unless Show.telecharge.any? { |show| user.should_enter_lotteries_for_show?(show:) }

        driver.get(BASE_URL)

        login(user.telecharge_accounts.facebook.sole) # TODO: support other providers

        driver.get(LOTTERY_PAGE_URL)

        lottery_rows.map(&method(:enter_lottery))
      ensure
        quit
      end

      private

      attr_reader :user

      def enter_lottery(lottery_row)
        return if lottery_row.text.match?(LOTTERY_ENTERED_REGEX)
        return unless user.should_enter_lotteries_for_show?(show: fetch_show(lottery_row))

        lottery = materialize_lottery(lottery_row)
        fill_and_submit_entry_form(lottery_row, lottery.ticket_limit)
        LotteryEntry.create!(lottery:, user:)
      end

      def fill_and_submit_entry_form(lottery_row, ticket_limit)
        ticket_select = lottery_row.find_element(By.CLASS_NAME, 'lottery_show_tickets').find_element(By.TAG_NAME, 'select')
        Select.new(ticket_select).select_by_visible_text("#{ticket_limit} tickets")

        entry_link = lottery_row.find_element(By.LINK_TEXT, 'ENTER')
        driver.execute_script('arguments[0].scrollIntoView();', entry_link) # action.scroll_to_element(entry_link)
        tries(4) { entry_link.click }

        tries(4) { lottery_row.find_element(By.XPATH, '//div[contains(text(), "Lottery Entered!")]') }
      end
    end
  end
end
