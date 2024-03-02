module Immutable
  def destroy
    raise ActiveRecord::ReadOnlyRecord, "#{self.class.name} is immutable"
  end

  def readonly?
    !new_record?
  end
end
