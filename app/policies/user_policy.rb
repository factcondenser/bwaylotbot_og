class UserPolicy
  def update?
    @user.admin?
  end
end
