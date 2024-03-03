class ShowSelectionPolicy < ApplicationPolicy
  def edit?
    update?
  end

  def create?
    user.admin? || (user == resource.user)
  end
end
