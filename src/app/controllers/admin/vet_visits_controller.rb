class Admin::VetVisitsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_vet_visit, only: [:show]

  def index
    @vet_visits = VetVisit
                    .includes(:pet, pet: :user)
                    .order(visit_date: :desc)
  end

  def show
  end

  def health_history
    @pets = Pet
              .includes(
                :user,
                :vet_visits,
                vaccinations: :vaccine,
                medication_courses: :medication
              )
              .order(:name)
  end

  private

  def set_vet_visit
    @vet_visit = VetVisit.find(params[:id])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end