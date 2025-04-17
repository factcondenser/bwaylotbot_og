module LotteryBots
  module Telecharge
    class EnterLotteries < Base
      include FunctionalObject

      attr_internal :user

      def call
        return unless user.should_enter_lotteries_for_provider?(provider: :telecharge)

        login(user.telecharge_accounts.sample)

        driver.get(LOTTERY_PAGE_URL)

        lottery_rows.each { |lottery_row| enter_lottery(lottery_row) }
      rescue FacebookTwoStepVerificationRequiresSolvingError
        nil
      ensure
        quit
      end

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
        scroll_to_element(entry_link)
        tries(2) { entry_link.click }

        tries(2) { lottery_row.find_element(By.XPATH, '//div[contains(text(), "Lottery Entered!")]') }
      end
    end
  end
end
