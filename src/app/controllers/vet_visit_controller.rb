class VetVisitController < ApplicationController
  before_action :authenticate_user!

  def index
    @vet_visits = VetVisit
                    .joins(:pet)
                    .where(pets: { user_id: current_user.id })
                    .includes(:pet)
                    .order(visit_date: :desc)

    @pets = current_user.pets.order(:name)

    @total_visits = @vet_visits.count
    @last_visit = @vet_visits.where("visit_date <= ?", Date.current).first
    @next_visit = @vet_visits.where("visit_date > ?", Date.current).order(:visit_date).first
  end

  def health_history
    @pet = current_user.pets.find(params[:pet_id])

    @vaccinations = @pet.vaccinations
                        .includes(:vaccine)
                        .order(vaccination_date: :desc)

    @vet_visits = @pet.vet_visits
                      .order(visit_date: :desc)

    @medication_courses = @pet.medication_courses
                              .includes(:medication)
                              .order(start_date: :desc)
  end

  def new
    @vet_visit = VetVisit.new
    @pets = current_user.pets.order(:name)
  end

  def create
    @vet_visit = VetVisit.new(vet_visit_params)

    pet = current_user.pets.find_by(id: params[:vet_visit][:pet_id])

    unless pet
      @vet_visit.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      @pets = current_user.pets.order(:name)
      return render :new, status: :unprocessable_entity
    end

    @vet_visit.pet = pet

    if @vet_visit.save
      redirect_to vet_visits_path, notice: "Dati veiksmīgi saglabāti"
    else
      @pets = current_user.pets.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])
  end

  def update
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])

    if @vet_visit.update(vet_visit_params)
      redirect_to vet_visits_path, notice: "Dati veiksmīgi atjaunināti"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])

    @vet_visit.destroy

    redirect_to vet_visits_path,
                notice: "Veterinārārsta apmeklējums veiksmīgi dzēsts!"
  end

  private

  def vet_visit_params
    params.require(:vet_visit).permit(
      :visit_date,
      :status,
      :veterinarian,
      :clinic,
      :diagnosis,
      :treatment,
      :notes
    )
  end
end