# README
## Usage
### Setup
Setup the database:
```zsh
$ bin/rails db:create db:migrate db:seed # from scratch
$ bin/rails db:reset # reset
$ bin/rails db:migrate:reset db:seed # reset with migrations
```
Start the Rails server:
```zsh
$ bin/rails s
```
Start Foreman to continuously rebuild Tailwind CSS:
```zsh
$ bin/dev
```
<!-- Start Sidekiq (visible at /admin/sidekiq):
```zsh
$ bundle exec sidekiq
``` -->
Start Resque (visible at /admin/resque):
```zsh
$ COUNT=2 QUEUE=* bin/rails resque:workers
```
### Track lotteries
```ruby
$ TrackLotteriesSchedulerJob.perform_now
```
### Enter lotteries
```ruby
$ EnterLotteriesSchedulerJob.perform_now
```

> [!NOTE]
> **Must validate first lottery registration for Broadway Direct**
> 1) Enter a Broadway Direct lottery one time on your own and click on the validation link in the email they send you.
> **Special instructions for Lucky Seat lotteries**
> For The Book of Mormon, Hadestown, Moulin Rouge!, and Spamalot:
> 1) Create a Lucky Seat account at https://www.luckyseat.com/account/signup. NOTE: If you plan to claim your tickets in person,
>    ensure the name on your account matches the name of the photo ID you will show when claiming your tickets.
> 2) Sign in to your Lucky Seat account at least once.
> 3) Provide your Lucky Seat email and password. These will only be used to enter Lucky Seat lotteries on your behalf.

## TODO:
### Production deployment
- [ ] Use [Resque](http://tutorials.jumpstartlab.com/topics/performance/background_jobs.html) to perform jobs in background processes while waiting for PyCall to be made thread-safe (https://github.com/mrkn/pycall.rb/issues/96) so that Sidekiq can be used instead.
  - [ ] Use Rescue scheduler for Cron-like scheduling: https://github.com/resque/resque-scheduler
- [ ] Deploy on Heroku w/ Sidekiq/Resque + Redis + Postgresql.
  - [ ] Use `heroku/python` and `heroku/ruby` buildpacks: https://github.com/mrkn/pycall.rb?tab=readme-ov-file#deploying-on-heroku
  - [ ] If headful causes issues, make it work in headless mode: https://github.com/ultrafunkamsterdam/undetected-chromedriver/issues/589.
  - [ ] Set up Sidekiq/Resque on Heroku: https://gist.github.com/efrapp/1290af276c55086a40c92a3bef9573b5.
  - [ ] Integrate Sidekiq/Resque + Rollbar: https://docs.rollbar.com/docs/sidekiq-integration.
### User features
- [ ] Support Lucky Seat lotteries.
- [ ] Show most recent price and ticket limit in ShowSelection form.
- [ ] Allow setting ticket qty (up to LotteryInfo#ticket_limit) for ShowSelection. If the ticket_limit changes, notify user and/or do best to accommodate. Currently always enters with max qty (user is required to buy all or none; excess can be sold on Theatr app).
- [ ] Allow setting max price so user will only be entered in lotteries for which total cost <= max price.
- [ ] Notify user (via email - or push one day) about lotteries they were entered into that day.
- [ ] Don't require dob on sign up(?) - might need to keep if Lucky Seat also requires this.
- [ ] Only require zip code if no Lucky Seat account(?)
### Code quality
- [ ] Use `has_secure_token :confirm_token` instead of rolling my own token.
- [ ] Audit authorization logic for all endpoints.
- [ ] Add specs for signup/signin, confirmation, models, services, and jobs.

