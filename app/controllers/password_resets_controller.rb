class PasswordResetsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  before_action :set_user, only: %i[edit update]

  def new
    @password_reset = PasswordReset.new
  end

  def edit
    handle_password_reset_user
  end

  def create
    @password_reset = PasswordReset.new(params_for_create)

    if @password_reset.valid?
      @password_reset.send!
      flash.now.notice = "A password reset email will be sent to #{@password_reset.email} if it is associated with an existing account."
      render :new, status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    handle_password_reset_user do
      if @user.update(**params_for_update, password_reset_token: nil)
        redirect_to new_session_path, notice: 'Your password has been reset. Please sign in to continue.'
      else
        render :edit, status: :unprocessable_entity
      end
    end
  end

  private

  def handle_password_reset_user
    if @user
      if @user.password_reset_token_expired?
        redirect_to new_password_reset_path, alert: 'Sorry, that password reset link was too old. Try resending the password reset email'
      elsif block_given?
        yield
      end
    else
      redirect_to new_password_reset_path, alert: 'Sorry, that password reset link was invalid. Try resending the password reset email.'
    end
  end

  def set_user
    @user = User.find_by(password_reset_token: params[:id])
  end

  def params_for_create
    params.require(:password_reset).permit(:email)
  end

  def params_for_update
    params.require(:user).permit(:password, :password_confirmation)
  end
end
