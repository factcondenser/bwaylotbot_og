class ShowSelectionPolicy < ApplicationPolicy
  def create? = admin? || own?
end
