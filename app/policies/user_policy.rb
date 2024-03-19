class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user.admin?

      scope.none
    end
  end

  def index? = admin?
  def show? = admin? || own?
  def create? = true
  def update? = admin? || own?
  def destroy? = admin?

  private

  def own? = user == resource
end
