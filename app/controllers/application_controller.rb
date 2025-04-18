class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  after_action :verify_authorized

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :current_user

  private

  def authenticate_user!
    return if current_user

    redirect_to new_session_path, alert: 'Please sign in.'
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id])
  end

  def user_not_authorized
    flash.alert = 'You are not authorized to perform this action.'
    redirect_back fallback_location: root_path
  end
end
