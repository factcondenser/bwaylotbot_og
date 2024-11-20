require 'resque'
require 'resque-scheduler'
require 'resque/scheduler/server'

rails_env = ENV['RAILS_ENV'] || 'development'
config_file = Rails.root.join('config', 'resque.yml')

resque_config = YAML.load(ERB.new(File.read(config_file)).result)
Resque.redis = resque_config[rails_env]
Resque.schedule = YAML.load_file(Rails.root.join('config', 'schedule.yml'))
