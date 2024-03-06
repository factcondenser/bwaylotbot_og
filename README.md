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
Start Sidekiq:
```zsh
$ bundle exec sidekiq
```
### Track lotteries
```zsh
$ TrackLotteriesSchedulerJob.perform_now
```
### Enter lotteries
```zsh
$ EnterLotteriesSchedulerJob.perform_now
```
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
- [ ] Audit authorization logic for all endpoints.
- [ ] Add specs for signup/signin, confirmation, models, services, and jobs.

