class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!, only: :home
  skip_after_action :verify_authorized

  def home
    redirect_to current_user || new_session_path
  end
end
