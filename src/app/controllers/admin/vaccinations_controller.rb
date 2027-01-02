class Admin::VaccinationsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_vaccination, only: [:show, :destroy]

  def index
    @vaccinations = Vaccination
                      .includes(:pet, :vaccine, :vet_visit, pet: :user)
                      .order(vaccination_date: :desc)

    @upcoming_vaccinations = Vaccination
                               .includes(:pet, :vaccine, pet: :user)
                               .latest_per_vaccine
                               .where("next_vaccination_date >= ?", Date.current)
                               .order(next_vaccination_date: :asc)
  end

  def show
  end

  def destroy
    if @vaccination.destroy
      redirect_to admin_vaccinations_path,
                  notice: "Ieraksts veiksmīgi dzēsts"
    else
      redirect_to admin_vaccination_path(@vaccination),
                  alert: "Vakcināciju neizdevās dzēst."
    end
  end

  private

  def set_vaccination
    @vaccination = Vaccination.find(params[:id])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end