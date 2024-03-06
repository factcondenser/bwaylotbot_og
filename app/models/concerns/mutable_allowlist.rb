module MutableAllowlist
  extend ActiveSupport::Concern

  included do
    @_attr_mutable = Set.new

    class << self
      attr_accessor :_attr_mutable
    end
  end

  class_methods do
    def attr_mutable(*mutable_attributes)
      self._attr_mutable = Set.new(mutable_attributes.map(&:to_s))
    end
  end

  def destroy
    raise ActiveRecord::ReadOnlyRecord, "#{self.class.name} is immutable"
  end

  def readonly?
    return false if new_record?

    changes_to_save.none? || changes_to_save.keys.any? { |attr| !attr.in?(self.class._attr_mutable) }
  end
end
