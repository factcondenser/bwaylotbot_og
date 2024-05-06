class TelechargeAccountPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      return scope.all if user.admin?

      scope.none
    end
  end

  def create? = true
  def update? = admin? || own?
  def destroy? = admin? || own?
end
