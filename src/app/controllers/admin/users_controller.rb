class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_user, only: [:show, :edit, :update, :destroy]

  def index
    @users = User.order(created_at: :desc)
  end

  def show
  end

  def edit
  end

  def update
    if @user == current_user && user_params[:role].present? && user_params[:role] != "admin"
      redirect_to edit_admin_user_path(@user),
                  alert: "Nevari atņemt administratora lomu savam kontam!"
      return
    end

    if @user.admin? && user_params[:role] == "owner" &&
       User.where(role: "admin").count <= 1
      redirect_to edit_admin_user_path(@user),
                  alert: "Sistēmā jābūt vismaz vienam administratoram!"
      return
    end

    if @user.update(user_params)
      redirect_to admin_user_path(@user),
                  notice: "Lietotāja dati veiksmīgi atjaunināti!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user == current_user
      redirect_to admin_users_path, alert: "Nevari izdzēst savu administratora kontu!"
      return
    end

    if @user.admin?
      redirect_to admin_users_path, alert: "Nevar izdzēst citu administratora kontu!"
      return
    end

    if @user.destroy
      redirect_to admin_users_path, notice: "Lietotāja konts veiksmīgi dzēsts!"
    else
      redirect_to admin_users_path, alert: "Lietotāja kontu neizdevās dzēst."
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :role)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end