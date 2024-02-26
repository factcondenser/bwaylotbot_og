class StaticPagesController < ApplicationController
  def home
    if current_user.present?
      redirect_to user_path(current_user)
    else
      redirect_to new_session_path
    end
  end
end
