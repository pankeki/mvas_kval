class Admin::UsersController < ApplicationController
  # Pārbauda, vai lietotājs ir pierakstījies sistēmā.
  before_action :authenticate_user!

  # Pārbauda, vai lietotājam ir administratora tiesības.
  before_action :require_admin

  # Pirms norādītajām darbībām atrod izvēlēto lietotāju.
  before_action :set_user, only: [:show, :edit, :update, :destroy]

  def index
    # Iegūst visus sistēmas lietotājus un sakārto tos pēc reģistrēšanās datuma, sākot ar jaunākajiem.
    @users = User.order(created_at: :desc)
  end

  def show
    # Parāda izvēlētā lietotāja informāciju.
  end

  def edit
    # Parāda izvēlētā lietotāja datu rediģēšanas formu.
  end

  def update
    # Pārbauda, vai administrators nemēģina savam kontam noņemt administratora lomu.
    if @user == current_user && user_params[:role].present? && user_params[:role] != "admin"
      redirect_to edit_admin_user_path(@user),
                  alert: "Nevari atņemt administratora lomu savam kontam!"
      return
    end

    # Pārbauda, vai netiek noņemta administratora loma pēdējam sistēmas administratoram.
    if @user.admin? && user_params[:role] == "owner" &&
       User.where(role: "admin").count <= 1
      redirect_to edit_admin_user_path(@user),
                  alert: "Sistēmā jābūt vismaz vienam administratoram!"
      return
    end

    # Mēģina atjaunināt izvēlētā lietotāja datus.
    if @user.update(user_params)
      # Ja atjaunināšana ir veiksmīga, atver lietotāja informācijas lapu.
      redirect_to admin_user_path(@user),
                  notice: "Lietotāja dati veiksmīgi atjaunināti!"
    else
      # Ja atjaunināšana neizdodas, atkārtoti parāda rediģēšanas formu ar kļūdu paziņojumiem.
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Neļauj administratoram izdzēst pašam savu kontu.
    if @user == current_user
      redirect_to admin_users_path,
                  alert: "Nevari izdzēst savu administratora kontu!"
      return
    end

    # Mēģina dzēst izvēlētā lietotāja kontu.
    if @user.destroy
      # Ja dzēšana ir veiksmīga, atgriež administratoru lietotāju sarakstā.
      redirect_to admin_users_path,
                  notice: "Lietotāja konts veiksmīgi dzēsts!"
    else
      # Ja dzēšana neizdodas, parāda kļūdas paziņojumu.
      redirect_to admin_users_path,
                  alert: "Lietotāja kontu neizdevās dzēst."
    end
  end

  private

  def set_user
    # Atrod lietotāju pēc ID, kas norādīts pieprasījumā.
    @user = User.find(params[:id])
  end

  def user_params
    # Atļauj no formas saņemt tikai norādītos lietotāja datus.
    params.require(:user).permit(:first_name, :last_name, :email, :role)
  end

  def require_admin
    # Pārbauda administratora tiesības un, ja lietotājam to nav, novirza viņu uz sākumlapu ar piekļuves kļūdas paziņojumu.
    unless current_user&.admin?
      redirect_to root_path, alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end