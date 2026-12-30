class SearchController < ApplicationController
  before_action :authenticate_user!

  def index
    @query = params[:q].to_s.strip

    @users = []
    @pets = []
    @vaccinations = []
    @vet_visits = []
    @medication_courses = []

    # Meklēšanu veic tikai tad, ja lietotājs ir ievadījis kādu tekstu.
    unless @query.blank?
      search_users if current_user.admin?
      search_pets
      search_vaccinations
      search_vet_visits
      search_medication_courses
    end

    if request.xhr?
      render partial: "search/results"
    end
  end

  private

  def search_users
    @users = User.where(
      # SQL nosacījums lai meklētu pēc vārda, uzvārda un e-pasta
      "first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q",
      q: "%#{@query}%"
    ).limit(10)
  end

  def search_pets
    # Administrators var meklēt visus mājdzīvniekus, bet lietotājs – tikai savus.
    scope = current_user.admin? ? Pet.all : current_user.pets

    @pets = scope.where(
      "name ILIKE :q OR species ILIKE :q OR breed ILIKE :q OR microchip_number ILIKE :q",
      q: "%#{@query}%"
    ).limit(10)
  end

  def search_vaccinations
    scope = Vaccination.joins(:pet, :vaccine).includes(:pet, :vaccine)

    scope = scope.where(pets: { user_id: current_user.id }) unless current_user.admin?

    @vaccinations = scope.where(
      "vaccines.name ILIKE :q OR vaccinations.notes ILIKE :q OR pets.name ILIKE :q",
      q: "%#{@query}%"
    ).limit(10)
  end

  def search_vet_visits
    scope = VetVisit.joins(:pet).includes(:pet)
    # Ierobežo rezultātus, lai lietotājs redzētu tikai saviem mājdzīvniekiem piesaistītos ierakstus.
    scope = scope.where(pets: { user_id: current_user.id }) unless current_user.admin?

    @vet_visits = scope.where(
      "vet_visits.veterinarian ILIKE :q OR vet_visits.clinic ILIKE :q OR vet_visits.diagnosis ILIKE :q OR vet_visits.treatment ILIKE :q OR vet_visits.notes ILIKE :q OR pets.name ILIKE :q",
      q: "%#{@query}%"
    ).limit(10)
  end

  def search_medication_courses
    scope = MedicationCourse.joins(:pet, :medication).includes(:pet, :medication)
    scope = scope.where(pets: { user_id: current_user.id }) unless current_user.admin?

    @medication_courses = scope.where(
      "medications.name ILIKE :q OR medication_courses.dose ILIKE :q OR medication_courses.frequency ILIKE :q OR medication_courses.notes ILIKE :q OR pets.name ILIKE :q",
      q: "%#{@query}%"
    ).limit(10)
  end
end