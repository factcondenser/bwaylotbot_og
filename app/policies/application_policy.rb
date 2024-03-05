class ApplicationPolicy
  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve = raise NotImplementedError, "You must define #resolve in #{self.class}"

    private

    attr_reader :user, :scope
  end

  attr_reader :user, :resource

  def initialize(user, resource)
    @user = user
    @resource = resource
  end

  def index? = false
  def show? = false
  def new? = create?
  def edit? = update?
  def create? = false
  def update? = false
  def destroy? = false

  private

  def admin? = user.admin?
  def own? = user == resource.user
end
