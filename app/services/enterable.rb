module Enterable
  extend ActiveSupport::Concern

  class_methods do
    def call(user:)
      new(user:).call
    end
  end

  included do
    private_class_method :new
  end

  def initialize(user:)
    @user = user

    super()
  end
end
