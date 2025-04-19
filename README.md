# README
## Usage
### Setup
Install Ruby dependencies:
```zsh
bundle
```
Install Python dependencies:
```zsh
pip install -r requirements.txt
```
Setup the database:
```zsh
$ bin/rails db:prepare # from scratch (a.k.a. bin/rails db:create db:migrate db:seed)
$ bin/rails db:reset # reset
$ bin/rails db:migrate:reset db:seed # reset with migrations
```
Start the Rails server. Also start Foreman to continuously rebuild Tailwind CSS:
```zsh
$ bin/dev
```
Start Solid Queue:
```zsh
$ [JOB_CONCURRENCY[=num]] bin/jobs
```
### Track lotteries
```ruby
$ TrackLotteriesSchedulerJob.perform_now
```
### Enter lotteries
```ruby
$ EnterLotteriesSchedulerJob.perform_now
```
### Troubleshooting
If you run into `This version of ChromeDriver only supports Chrome version X. Current browser version is Y` where Y is greater than X:
1) Delete all files in `~/Library/Application\ Support/undetected_chromedriver`. This path will be different if not on MacOS.
2) Set `user_multi_procs: false` in the driver constructor.
3) Run the script once to regenerate the patched chromedriver we deleted in step 1.
4) Set `user_multi_procs: true` in the driver constructor and try the script again.

If you need to drop the `bwaylotbot_development_queue` database, you'll first need to `kill -9` all connections to it. List all postgres connections:
```
ps -ef | grep postgres
```

> [!NOTE]
> **Instructions for Broadway Direct lotteries**
> For `Show.broadway_direct.pluck(&:name)`:
> 1) The first time you enter a Broadway Direct lottery, you must click on the validation link in the email they send you. You
>    only have to do this once.
> **Instructions for Lucky Seat lotteries**
> For `Show.lucky_seat.pluck(&:name)`:
> 1) Create a Lucky Seat account at https://www.luckyseat.com/account/signup. NOTE: If you plan to claim your tickets in person,
>    ensure the name on your account matches the name of the photo ID you will show when claiming your tickets.
> 2) Sign in to your Lucky Seat account at least once.
> 3) Provide your Lucky Seat email and password. These will only be used to enter Lucky Seat lotteries on your behalf.
> **Instructions for Telecharge lotteries**
> For `Show.telechard.pluck(&:name)`:
> 1) Create a burner social media account using your real(?) first and last name and the email where you want to be notified
>    about Telecharge lottery wins.
> 2) Sign in to Telecharge lotteries using the burner social media account you created.
> 3) Provide your Telecharge burner social media account email and password. These will only be used to enter Telecharge
>    lotteries on your behalf.

## TODO:
### Production deployment
- [x] Use [Resque](http://tutorials.jumpstartlab.com/topics/performance/background_jobs.html) to perform jobs in background processes while waiting for PyCall to be made thread-safe (https://github.com/mrkn/pycall.rb/issues/96) so that Sidekiq can be used instead.
  - [x] Use Rescue scheduler for Cron-like scheduling: https://github.com/resque/resque-scheduler.
- [x] Replace Resque with Solid Queue.
- [ ] Deploy on Heroku w/ ~Sidekiq/Resque + Redis~ Solid Queue + Postgresql.
  - [x] Use `heroku/python` and `heroku/ruby` buildpacks: https://github.com/mrkn/pycall.rb?tab=readme-ov-file#deploying-on-heroku.
  - [ ] ~If headful causes issues, make it work in headless mode: https://github.com/ultrafunkamsterdam/undetected-chromedriver/issues/589.~
  - [ ] Try Browserbase: https://www.browserbase.com/
  - [ ] ~Set up Sidekiq/Resque on Heroku: https://gist.github.com/efrapp/1290af276c55086a40c92a3bef9573b5.~
  - [ ] Integrate ~Sidekiq/Resque + Rollbar: https://docs.rollbar.com/docs/sidekiq-integration~ Solid Queue + Rollbar.
  - [ ] Retry jobs on failure.
### User features
- [x] Support Lucky Seat lotteries.
- [x] Support Telecharge lotteries.
- [ ] Explore Broadway Roulette and Broadway for Broke People features.
- [ ] Build minimal site with Stripe integration to validate business model ($5 to pick whatever shows and be entered until you win).
- [ ] ~Support Lincoln Center lotteries?~
- [ ] Support TodayTix lotteries (appium).
- [ ] Support Hamilton lottery (appium).
- [ ] Show most recent regular vs. lottery ticket price and ticket limit in ShowSelection form.
- [ ] Allow setting phone number for receiving sms/push when users win.
- [ ] Allow setting ticket qty (up to LotteryInfo#ticket_limit) for ShowSelection. If the ticket_limit changes, notify user and/or do best to accommodate. Currently always enters with max qty (user is required to buy all or none; excess can be sold on Theatr app).
- [ ] Allow setting max price so user will only be entered in lotteries for which total cost <= max price.
- [ ] Notify user (via email - or push one day) about lotteries they were entered into that day. Get phone number from Lucky Seat account if present, or ask user to provide.
- [ ] Only allow selecting shows for which the user meets provider requirements.
- [ ] Track `draws_at` and `purchase_period` when available
### Code quality
- [ ] Consolidate `LuckySeatAccount` and `TelechargeAccount` (just `Login`; provider enum - lucky_seat, facebook, linkedin, twitter)
  - [ ] Reuse Facebook and Twitter logins for both Telecharge and Lincoln Center
- [ ] Use `has_secure_token :confirm_token` instead of rolling my own token.
- [ ] Audit authorization logic for all endpoints.
- [ ] Add specs for signup/signin, confirmation, models, services, and jobs.

