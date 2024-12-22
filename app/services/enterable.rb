module Enterable
  def self.call(user:)
    new(user:).call
  end

  def initialize(user:)
    @user = user
  end
  private_class_method :new
end
