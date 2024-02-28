class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!

  helper_method :current_user

  def authenticate_user!
    return if current_user

    redirect_to new_session_path, alert: 'Please sign in.'
  end

  def current_user
    # If session[:user_id] is nil, set it to nil, otherwise find the user by id.
    @current_user ||= session[:user_id] && User.find_by(id: session[:user_id])
  end
end
