class TelechargeAccountsController < ApplicationController
  before_action :authorize_telecharge_account, only: %i[new create]
  before_action :set_telecharge_account, only: %i[edit update destroy]

  # GET /telecharge_accounts/new
  def new
    @telecharge_account = TelechargeAccount.new(user_id: params[:user_id])
  end

  # GET /telecharge_accounts/1/edit
  def edit; end

  # POST /telecharge_accounts
  def create
    @telecharge_account = TelechargeAccount.new(telecharge_account_params)

    if @telecharge_account.save
      redirect_to @telecharge_account.user, notice: 'Telecharge account info saved.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /telecharge_accounts/1
  def update
    if @telecharge_account.update(telecharge_account_params)
      redirect_to @telecharge_account.user, notice: 'Changes saved.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /telecharge_accounts/1
  def destroy
    @telecharge_account.destroy!
    redirect_to root_path, notice: 'Telecharge account info removed.'
  end

  private

  def authorize_telecharge_account
    authorize TelechargeAccount
  end

  def set_telecharge_account
    @telecharge_account = authorize TelechargeAccount.find(params[:id])
  end

  def telecharge_account_params
    params.require(:telecharge_account).permit(:user_id, :provider, :email, :password, :password_confirmation)
  end
end
