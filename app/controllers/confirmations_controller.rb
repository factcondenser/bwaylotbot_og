class ConfirmationsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  def show
    user = User.find_by(confirm_token: params[:id])

    if user
      if user.confirm_token_expired?
        redirect_to new_confirmation_path, alert: 'Sorry, that confirmation link was too old. Try resending the confirmation email'
      else
        user.confirm!
        redirect_to new_session_path, notice: 'Your email has been confirmed. Please sign in to continue.'
      end
    else
      redirect_to new_confirmation_path, alert: 'Sorry, that confirmation link was invalid. Try resending the confirmation email.'
    end
  end

  def new
    @confirmation = Confirmation.new
  end

  def create
    @confirmation = Confirmation.new(confirmation_params)

    if @confirmation.valid?
      @confirmation.send!
      flash.now.notice = "A confirmation email will be sent to #{@confirmation.email} if it is associated with an existing, unconfirmed account."
      render :new, status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def confirmation_params
    params.require(:confirmation).permit(:email)
  end
end
