class VaccinationController < ApplicationController
  before_action :authenticate_user!

  def index
    pet_ids = current_user.pets.select(:id)

    @vaccinations = Vaccination
                      .includes(:pet, :vaccine)
                      .where(pet_id: pet_ids)
                      .order(vaccination_date: :desc)

    @total_vaccinations = @vaccinations.count

    @completed_vaccinations = @vaccinations
                                .where("vaccination_date <= ?", Date.current)
                                .count

    @upcoming_vaccinations = @vaccinations
                               .where.not(next_vaccination_date: nil)
                               .where("next_vaccination_date >= ?", Date.current)
                               .order(:next_vaccination_date)
  end

  def new
    @vaccination = Vaccination.new
    load_form_collections
  end

  def edit
    @vaccination = Vaccination
                     .joins(:pet)
                     .where(pets: { user_id: current_user.id })
                     .find(params[:id])

    load_form_collections
  end

  def update
    @vaccination = Vaccination
                     .joins(:pet)
                     .where(pets: { user_id: current_user.id })
                     .find(params[:id])

    attributes = vaccination_params

    pet = current_user.pets.find_by(id: attributes[:pet_id])
    vaccine = Vaccine.find_by(id: attributes[:vaccine_id])

    vet_visit = VetVisit
                  .joins(:pet)
                  .where(pets: { user_id: current_user.id })
                  .find_by(id: attributes[:vet_visit_id])

    @vaccination.assign_attributes(
      attributes.except(:pet_id, :vaccine_id, :vet_visit_id)
    )

    @vaccination.pet = pet if pet
    @vaccination.vaccine = vaccine if vaccine
    @vaccination.vet_visit = vet_visit if vet_visit

    @vaccination.errors.add(:pet, "nav atrasts vai tev nepieder") unless pet
    @vaccination.errors.add(:vaccine, "nav atrasta") unless vaccine
    @vaccination.errors.add(:vet_visit, "nav atrasts vai tev nepieder") unless vet_visit

    if pet && vet_visit && pet.id != vet_visit.pet_id
      @vaccination.errors.add(
        :vet_visit,
        "jābūt saistītam ar izvēlēto mājdzīvnieku"
      )
    end

    if @vaccination.errors.any?
      load_form_collections
      render :edit, status: :unprocessable_entity
    elsif @vaccination.save
      redirect_to vaccinations_path,
                  notice: "Vakcinācija veiksmīgi atjaunināta!"
    else
      load_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def create
    attributes = vaccination_params

    pet = current_user.pets.find_by(id: attributes[:pet_id])

    vaccine = Vaccine.find_by(id: attributes[:vaccine_id])

    vet_visit = VetVisit
                  .joins(:pet)
                  .where(pets: { user_id: current_user.id })
                  .find_by(id: attributes[:vet_visit_id])

    @vaccination = Vaccination.new(
      attributes.except(:pet_id, :vaccine_id, :vet_visit_id)
    )

    @vaccination.pet = pet if pet
    @vaccination.vaccine = vaccine if vaccine
    @vaccination.vet_visit = vet_visit if vet_visit

    @vaccination.errors.add(:pet, "nav atrasts vai tev nepieder") unless pet
    @vaccination.errors.add(:vaccine, "nav atrasta") unless vaccine
    @vaccination.errors.add(:vet_visit, "nav atrasts vai tev nepieder") unless vet_visit

    if pet && vet_visit && pet.id != vet_visit.pet_id
      @vaccination.errors.add(
        :vet_visit,
        "jābūt saistītam ar izvēlēto mājdzīvnieku"
      )
    end

    if @vaccination.errors.any?
      load_form_collections
      render :new, status: :unprocessable_entity
    elsif @vaccination.save
      redirect_to vaccinations_path,
                  notice: "Vakcinācija veiksmīgi pievienota!"
    else
      load_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @vaccination = Vaccination
                     .joins(:pet)
                     .where(pets: { user_id: current_user.id })
                     .find(params[:id])

    @vaccination.destroy

    redirect_to vaccinations_path,
                notice: "Vakcinācija veiksmīgi dzēsta!"
  end

  private

  def vaccination_params
    params.require(:vaccination).permit(
      :pet_id,
      :vaccine_id,
      :vet_visit_id,
      :vaccination_date,
      :next_vaccination_date,
      :notes
    )
  end

  def load_form_collections
    @pets = current_user.pets.order(:name)
    @vaccines = Vaccine.order(:name)

    @vet_visits = VetVisit
                    .joins(:pet)
                    .where(pets: { user_id: current_user.id })
                    .includes(:pet)
                    .order(visit_date: :desc)
  end
end