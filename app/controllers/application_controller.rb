class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  after_action :verify_authorized

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  rescue_from RailsCloudflareTurnstile::Forbidden do
    head :forbidden
  end

  helper_method :current_user

  def authenticate_user!
    return if current_user

    redirect_to new_session_path, alert: 'Please sign in.'
  end

  def current_user
    # If session[:user_id] is nil, set it to nil, otherwise find the user by id.
    @current_user ||= session[:user_id] && User.find_by(id: session[:user_id])
  end

  private

  def user_not_authorized
    flash[:alert] = 'You are not authorized to perform this action.'
    redirect_back fallback_location: root_path
  end
end
