class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user.admin?

      scope.none
    end
  end

  def index?
    user.admin?
  end

  def show?
    user == resource
  end

  def new?
    create?
  end

  def edit?
    update?
  end

  def create?
    true
  end

  def update?
    user.admin? || (user == resource)
  end

  def destroy?
    user.admin?
  end
end
