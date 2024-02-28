class UserMailer < ApplicationMailer
  before_action :set_user

  def confirmation
    mail(to: @user.email, subject: 'Welcome to BwayLotBot')
  end

  private

  def set_user
    @user = params[:user]
  end
end
