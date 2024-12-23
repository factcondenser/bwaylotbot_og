class ApplicationJob < ActiveJob::Base
  include Rollbar::ActiveJob

  rescue_from(JobDisabledViaEnvVarError) do
    true
  end

  # Automatically retry jobs that encountered a deadlock
  # retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError

  queue_as :default

  before_perform do |job|
    raise JobDisabledViaEnvVarError if ENV["#{job.class.name.underscore.upcase}_DISABLED"].present?
  end
end
