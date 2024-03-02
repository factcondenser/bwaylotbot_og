module LotteryBots
  class BroadwayDirect < Base
    BASE_URL = 'https://lottery.broadwaydirect.com/show/'.freeze
    DATE_TIME_FORMAT = '%D %l:%M %P'.freeze # e.g. '03/01/24 8:00 pm'

    def call
      driver.get("#{BASE_URL}#{show.path}")

      wait.until { driver.find_element(:class, 'lotteries-row') } # wait for lottery rows

      lottery_rows = driver.find_elements(:class, 'lotteries-row')
      lottery_rows.map(&method(:handle_row))

      driver.quit
    end

    private

    def handle_row(lottery_row)
      lottery_details = lottery_row.find_elements(:tag_name, :td)
      show_time = parse_show_time(lottery_details[0])
      status, opens_at, closes_at = parse_status(lottery_details[1])
      ticket_limit = parse_ticket_limit(lottery_details[2])
      price_per_ticket = parse_price_per_ticket(lottery_details[3])

      lottery = Lottery.create_or_find_by!(show:, show_time:)
      LotteryInfo.create!(lottery:, status:, opens_at:, closes_at:, ticket_limit:, price_per_ticket:)
      return unless lottery.open?

      link = lottery_row.find_element(:class, 'enter-lottery-link')

      url = link.attribute(:href)
      query_params = CGI.parse(URI.parse(url).query)
      cookies = driver.manage.all_cookies
      cf_clearance = cookies.find { |c| c[:name] == 'cf_clearance' }[:value]

      debugger # TODO: try Capybara
      # link.click

      # wait.until { driver.find_element(:tag_name, :iframe) } # wait for lottery entry iframe

      # iframes = driver.find_elements(:tag_name, :iframe)
      # iframe = iframes.find { |ifr| ifr.attribute(:src).match?(/enter-lottery/) }
      # driver.switch_to.frame(iframe)

      # button = wait.until { driver.find_element(:tag_name, :input) } # wait for cloudflare verification button

      # button.click

      # element = wait.until { driver.find_element(:id, 'dlslot_name_first') } # wait for lottery entry form
    end

    def create_lottery_entry_from(lottery_row)

    end

    def parse_show_time(element)
      Time.strptime(element.text.strip, DATE_TIME_FORMAT)
    end

    def parse_status(element)
      status_text = element.text.strip

      case status_text
      when /\AOpens/
        opens_at = parse_opens_at(status_text)
        [LotteryInfo.statuses.fetch(:upcoming), opens_at, nil]
      when /\AActive/
        closes_at = parse_closes_at(status_text)
        [LotteryInfo.statuses.fetch(:open), nil, closes_at]
      when /\AClosed/
        [LotteryInfo.statuses.fetch(:closed), nil, nil]
      end
    end

    def parse_opens_at(string)
      opens_at = string.delete_prefix('Opens ').gsub(' at ', ' ')

      begin
        Time.strptime(opens_at, DATE_TIME_FORMAT)
      rescue ArgumentError
        Time.zone.parse(opens_at)
      end
    end

    def parse_closes_at(string)
      closes_at = string.delete_prefix('Active/ Closes ').gsub(' at ', ' ')

      begin
        Time.strptime(closes_at, DATE_TIME_FORMAT)
      rescue ArgumentError
        Time.zone.parse(closes_at)
      end
    end

    def parse_ticket_limit(element)
      element.text.strip.to_i
    end

    def parse_price_per_ticket(element)
      element.text.strip.to_money
    end
  end
end

# TODO: try making request with arbritrary nonce or no nonce
# conn = Faraday.new(
#   url: 'https://lottery.broadwaydirect.com/enter-lottery',
#   headers: {
#     'Content-Type' => 'application/json'
#   }
# )

# response = conn.post('/post') do |req|
#   query_params.each { |k, v| req.params[k] = v }

#   req.body = {query: 'chunky bacon'}.to_json
# end
#
# HEADER
#
# Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7
# Accept-Encoding: gzip, deflate, br, zstd
# Accept-Language: en-US,en;q=0.9
# Cache-Control: max-age=0
# Content-Length: 348
# Content-Type: application/x-www-form-urlencoded
# Cookie: cf_clearance=_Gw7UuOSouxAXS7RrxQYqvnC7eZdoX2PdJzbHj2kGjQ-1709287340-1.0-ASXK442lZcg7zp0Dbm/mq5V8rvopTFvsnx9JKwQKp1UiLU2mEVKd6rtTjlJ+DuklqgEJdxWiqfjxhEU+ALxpx3g=
# Origin: https://lottery.broadwaydirect.com
# Referer: https://lottery.broadwaydirect.com/enter-lottery/?lottery=744674&window=popup
# Sec-Ch-Ua: "Chromium";v="122", "Not(A:Brand";v="24", "Google Chrome";v="122"
# Sec-Ch-Ua-Mobile: ?1
# Sec-Ch-Ua-Platform: "Android"
# Sec-Fetch-Dest: iframe
# Sec-Fetch-Mode: navigate
# Sec-Fetch-Site: same-origin
# Sec-Fetch-User: ?1
# Upgrade-Insecure-Requests: 1
# User-Agent: Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Mobile Safari/537.36

# BODY

# dlslot_name_first: Mark
# dlslot_name_last: Pan
# dlslot_ticket_qty: 2
# dlslot_email: markpan@live.com
# dlslot_dob_month: 03
# dlslot_dob_day: 31
# dlslot_dob_year: 1993
# dlslot_zip: 54401
# dlslot_country: 2
# dlslot_agree: true
# dlslot_website:
# dlslot_performance_id: 744674
# dlslot_nonce: f8b0c7b3c6
# _wp_http_referer: /enter-lottery/?lottery=744674&window=popup
