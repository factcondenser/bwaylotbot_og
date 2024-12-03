class PasswordResetsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  def new
    @password_reset = PasswordReset.new
  end

  def edit
    @user = User.find_by(password_reset_token: params[:id])

    if @user
      if @user.password_reset_token_expired?
        redirect_to new_password_reset_path, alert: 'Sorry, that password reset link was too old. Try resending the password reset email'
      end
    else
      redirect_to new_password_reset_path, alert: 'Sorry, that password reset link was invalid. Try resending the password reset email.'
    end
  end

  def create
    @password_reset = PasswordReset.new(password_reset_params_for_create)

    if @password_reset.valid?
      @password_reset.send!
      flash.now.notice = "A password reset email will be sent to #{@password_reset.email} if it is associated with an existing account."
      render :new, status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def password_reset_params_for_create
    params.require(:password_reset).permit(:email)
  end

  def password_reset_params_for_update
    params.require(:password_reset).permit(:password, :password_confirmation)
  end
end
