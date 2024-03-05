class LuckySeatAccountsController < ApplicationController
  before_action :authorize_lucky_seat_account, only: %i[new create]
  before_action :set_lucky_seat_account, only: %i[edit update destroy]

  # GET /lucky_seat_accounts/new
  def new
    @lucky_seat_account = LuckySeatAccount.new(user_id: params[:user_id])
  end

  # GET /lucky_seat_accounts/1/edit
  def edit; end

  # POST /lucky_seat_accounts
  def create
    @lucky_seat_account = LuckySeatAccount.new(lucky_seat_account_params)

    if @lucky_seat_account.save
      redirect_to @lucky_seat_account.user, notice: 'Lucky Seat account info saved.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /lucky_seat_accounts/1
  def update
    if @lucky_seat_account.update(lucky_seat_account_params)
      redirect_to @lucky_seat_account.user, notice: 'Changes saved.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /lucky_seat_accounts/1
  def destroy
    @lucky_seat_account.destroy!
    redirect_to root_path, notice: 'Lucky Seat account info removed.'
  end

  private

  def authorize_lucky_seat_account
    authorize LuckySeatAccount
  end

  def set_lucky_seat_account
    @lucky_seat_account = authorize LuckySeatAccount.find(params[:id])
  end

  def lucky_seat_account_params
    params.require(:lucky_seat_account).permit(:user_id, :email, :password, :password_confirmation)
  end
end
