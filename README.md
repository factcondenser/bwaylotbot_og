# README

## TODO:
- [ ] Use Resque to perform jobs in background processes while waiting for PyCall to be made thread-safe so that Sidekiq can be used instead.
- [ ] Support Lucky Seat lotteries
- [ ] Audit authorization logic for all endpoints.
- [ ] Add specs for signup/signin, confirmation, models, services, jobs
- [ ] Rearrange home page UI (maybe redirect to ShowSelectionsController#index isntead of current user page).
- [ ] Show most recent price and ticket limit in ShowSelection form.
- [ ] Allow setting ticket qty (up to LotteryInfo#ticket_limit) for ShowSelection. If the ticket_limit changes, notify user and/or do best to accommodate. Currently always enters with max qty (user is required to buy all or none; excess can be sold on Theatr app).
- [ ] Allow setting max price so user will only be entered in lotteries for which total cost <= max price.
- [ ] Notify user (via email - or push one day) about lotteries they were entered into that day.
- [ ] Don't require dob on sign up(?) - might need to keep if Lucky Seat also requires this.
- [ ] Only require zip code if no Lucky Seat account(?)

## Usage
#### Track lotteries
```zsh
$ TrackLotteriesSchedulerJob.perform_now
```
#### Enter lotteries
```zsh
$ EnterLotteriesSchedulerJob.perform_now
```
