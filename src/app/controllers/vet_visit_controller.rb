class VetVisitController < ApplicationController
  # Pārbauda, vai lietotājs ir pierakstījies sistēmā.
  before_action :authenticate_user!

  def index
    # Iegūst pašreizējā lietotāja mājdzīvnieku veterinārārsta apmeklējumus.
    # Apmeklējumi tiek sakārtoti pēc datuma, sākot ar jaunākajiem.
    @vet_visits = VetVisit
                    .joins(:pet)
                    .where(pets: { user_id: current_user.id })
                    .includes(:pet)
                    .order(visit_date: :desc)

    # Iegūst lietotāja mājdzīvniekus un sakārto tos pēc vārda.
    @pets = current_user.pets.order(:name)

    # Saskaita visus veterinārārsta apmeklējumus.
    @total_visits = @vet_visits.count

    # Atrod pēdējo apmeklējumu, kura datums jau ir pienācis vai pagājis.
    @last_visit = @vet_visits.where("visit_date <= ?", Date.current).first

    # Atrod tuvāko nākamo veterinārārsta apmeklējumu.
    @next_visit = @vet_visits.where("visit_date > ?", Date.current).order(:visit_date).first
  end

  def health_history
    # Atrod izvēlēto mājdzīvnieku starp pašreizējā lietotāja mājdzīvniekiem.
    @pet = current_user.pets.find(params[:pet_id])

    # Iegūst mājdzīvnieka vakcinācijas un saistītos vakcīnu datus.
    # Ieraksti tiek sakārtoti pēc vakcinācijas datuma, sākot ar jaunākajiem.
    @vaccinations = @pet.vaccinations
                        .includes(:vaccine)
                        .order(vaccination_date: :desc)

    # Iegūst mājdzīvnieka veterinārārsta apmeklējumus, sakārtojot tos pēc datuma, sākot ar jaunākajiem.
    @vet_visits = @pet.vet_visits
                      .order(visit_date: :desc)

    # Iegūst mājdzīvnieka medikamentu lietošanas kursus un saistīto medikamentu datus.
    # Kursi tiek sakārtoti pēc sākuma datuma, sākot ar jaunākajiem.
    @medication_courses = @pet.medication_courses
                              .includes(:medication)
                              .order(start_date: :desc)
  end

  def new
    # Izveido jaunu veterinārārsta apmeklējuma objektu.
    @vet_visit = VetVisit.new

    # Iegūst lietotāja mājdzīvniekus, kurus var izvēlēties apmeklējuma pievienošanas formā.
    @pets = current_user.pets.order(:name)
  end

  def create
    # Izveido jaunu veterinārārsta apmeklējuma objektu ar formas datiem.
    @vet_visit = VetVisit.new(vet_visit_params)

    # Pārbauda, vai izvēlētais mājdzīvnieks pieder pašreizējam lietotājam.
    pet = current_user.pets.find_by(id: params[:vet_visit][:pet_id])

    # Ja mājdzīvnieks nav atrasts, pievieno kļūdas paziņojumu un atkārtoti parāda apmeklējuma pievienošanas formu.
    unless pet
      @vet_visit.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      @pets = current_user.pets.order(:name)
      return render :new, status: :unprocessable_entity
    end

    # Piesaista veterinārārsta apmeklējumam atrasto mājdzīvnieku.
    @vet_visit.pet = pet

    # Mēģina saglabāt jauno veterinārārsta apmeklējumu.
    if @vet_visit.save
      # Pēc veiksmīgas saglabāšanas atgriež lietotāju apmeklējumu sarakstā.
      redirect_to vet_visits_path, notice: "Dati veiksmīgi saglabāti"
    else
      # Ja saglabāšana neizdodas, atkārtoti ielādē mājdzīvnieku sarakstu un parāda formu ar kļūdu paziņojumiem.
      @pets = current_user.pets.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Atrod rediģējamo apmeklējumu, pārbaudot, vai tas ir saistīts ar pašreizējā lietotāja mājdzīvnieku.
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])
  end

  def update
    # Atrod atjaunināmo apmeklējumu, pārbaudot lietotāja piekļuves tiesības.
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])

    # Mēģina atjaunināt veterinārārsta apmeklējuma datus.
    if @vet_visit.update(vet_visit_params)
      # Pēc veiksmīgas atjaunināšanas atgriež lietotāju apmeklējumu sarakstā.
      redirect_to vet_visits_path, notice: "Dati veiksmīgi atjaunināti"
    else
      # Ja atjaunināšana neizdodas, parāda rediģēšanas formu ar kļūdu paziņojumiem.
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Atrod dzēšamo apmeklējumu, pārbaudot, vai tas ir saistīts ar pašreizējā lietotāja mājdzīvnieku.
    @vet_visit = VetVisit
                   .joins(:pet)
                   .where(pets: { user_id: current_user.id })
                   .find(params[:id])

    # Dzēš izvēlēto veterinārārsta apmeklējuma ierakstu.
    @vet_visit.destroy

    # Pēc dzēšanas atgriež lietotāju apmeklējumu sarakstā.
    redirect_to vet_visits_path,
                notice: "Veterinārārsta apmeklējums veiksmīgi dzēsts!"
  end

  private

  def vet_visit_params
    # Atļauj saņemt tikai norādītos laukus no veterinārārsta apmeklējuma formas.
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