class ConfirmationsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    user = User.find_by(confirm_token: params[:id])

    if user
      if user.confirm_token_expired?
        redirect_to root_path, alert: 'Sorry, that confirmation link was too old.'
      else
        user.confirm!
        redirect_to root_path, notice: 'Your email has been confirmed. Please sign in to continue.'
      end
    else
      redirect_to root_path, alert: 'Sorry, that confirmation link was invalid.'
    end
  end

  def new
    @confirmation = Confirmation.new
  end

  def create
    @confirmation = Confirmation.new(confirmation_params)

    if @confirmation.valid?
      @confirmation.send!
      notice = "A confirmation email will be sent to #{@confirmation.email} if it is associated with an existing, unconfirmed account."
      redirect_to root_path, notice:
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def confirmation_params
    params.require(:confirmation).permit(:email)
  end
end
