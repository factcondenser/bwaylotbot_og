class UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[new create]

  before_action :authorize_user, only: %i[index new create]
  before_action :set_user, only: %i[show edit update destroy]

  prepend_before_action :validate_cloudflare_turnstile, only: :create

  # GET /users
  def index
    @users = policy_scope(User)
  end

  # GET /users/1
  def show
    @shows = Show.order(:name)
    @selected_show_ids = @user.shows.pluck(:id)
    @lucky_seat_account = @user.lucky_seat_account
    @telecharge_accounts = @user.telecharge_accounts
  end

  # GET /users/new
  def new
    @user = User.new
  end

  # GET /users/1/edit
  def edit; end

  # POST /users
  def create
    @user = User.new(user_params)

    if @user.save
      @user.send_confirmation_email!
      redirect_to root_path, notice: "A confirmation email has been sent to #{@user.email}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      redirect_to @user, notice: 'Changes saved.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy!
    redirect_to root_path, notice: 'Account removed.'
  end

  private

  def authorize_user
    authorize User
  end

  def set_user
    @user = authorize User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :first_name, :last_name, :date_of_birth, :zip_code, :email, :password, :password_confirmation
    )
  end
end
