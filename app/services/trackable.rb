module Trackable
  extend ActiveSupport::Concern

  class_methods do
    delegate :call, to: :new
  end

  included do
    private_class_method :new
  end
end
