class StaticPagesController < ApplicationController
  def home
    redirect_to current_user || new_session_path
  end
end
