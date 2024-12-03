require 'resque/server'
require 'sidekiq/web'
require 'sidekiq/cron/web'

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  # get 'up' => 'rails/health#show', :as => :rails_health_check

  constraints(AdminConstraint.new) do
    namespace :admin do
      mount Resque::Server.new, at: '/resque'
      mount Sidekiq::Web => '/sidekiq'
    end
  end

  root 'static_pages#home'

  resources :confirmations, only: %i[show new create]
  resources :lucky_seat_accounts, only: %i[new edit create update destroy]
  resources :password_resets, only: %i[new edit create update]
  resources :sessions, only: %i[new create destroy]
  resources :show_selections, only: %i[create]
  resources :telecharge_accounts, only: %i[new edit create update destroy]
  resources :users
end
