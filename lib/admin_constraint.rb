class AdminConstraint
  def matches?(request)
    current_user = request.session[:user_id] && User.find_by(id: request.session[:user_id])
    current_user&.admin?
  end
end
