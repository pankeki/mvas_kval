class VaccinationController < ApplicationController
  before_action :authenticate_user!

  def index
    pet_ids = current_user.pets.select(:id)

    # Ieraksti tiek sakārtoti pēc vakcinācijas datuma, sākot ar jaunākajiem.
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

    # Piesaista vakcinācijas ierakstam mājdzīvnieku, ja tas ir norādīts
    @vaccination.pet = pet if pet
    @vaccination.vaccine = vaccine if vaccine
    @vaccination.vet_visit = vet_visit if vet_visit

    @vaccination.errors.add(:pet, "nav atrasts vai tev nepieder") unless pet
    @vaccination.errors.add(:vaccine, "nav atrasta") unless vaccine
    @vaccination.errors.add(:vet_visit, "nav atrasts vai tev nepieder") unless vet_visit

    # Pārbauda, vai veterinārārsta apmeklējums ir saistīts ar izvēlēto mājdzīvnieku.
    if pet && vet_visit && pet.id != vet_visit.pet_id
      # Pievieno kļūdas paziņojumu, ja izvēlētais apmeklējums pieder citam mājdzīvniekam.
      @vaccination.errors.add(
        :vet_visit,
        "jābūt saistītam ar izvēlēto mājdzīvnieku"
      )
    end

    # Ja ir atrastas kļūdas, atkārtoti ielādē formas izvēlnēm nepieciešamos datus un parāda vakcinācijas rediģēšanas formu.
    if @vaccination.errors.any?
      load_form_collections
      render :edit, status: :unprocessable_entity

      # Ja kļūdu nav, mēģina saglabāt atjaunināto vakcinācijas ierakstu.
    elsif @vaccination.save
      # Pēc veiksmīgas saglabāšanas atgriež lietotāju vakcināciju sarakstā.
      redirect_to vaccinations_path,
                  notice: "Vakcinācija veiksmīgi atjaunināta!"

      # Ja saglabāšana neizdodas, atkārtoti ielādē formas datus un parāda rediģēšanas formu ar kļūdu paziņojumiem.
    else
      load_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def create
    # Iegūst no formas iesniegtos vakcinācijas datus.
    attributes = vaccination_params

    # Atrod izvēlēto mājdzīvnieku starp pašreizējā lietotāja mājdzīvniekiem.
    pet = current_user.pets.find_by(id: attributes[:pet_id])

    # Atrod izvēlēto vakcīnu pēc tās ID.
    vaccine = Vaccine.find_by(id: attributes[:vaccine_id])

    # Atrod veterinārārsta apmeklējumu, kas pieder pašreizējā lietotāja mājdzīvniekam.
    vet_visit = VetVisit
                  .joins(:pet)
                  .where(pets: { user_id: current_user.id })
                  .find_by(id: attributes[:vet_visit_id])

    # Izveido jaunu vakcinācijas ierakstu, neiekļaujot atsevišķos saistīto ierakstu ID.
    @vaccination = Vaccination.new(
      attributes.except(:pet_id, :vaccine_id, :vet_visit_id)
    )

    # Piesaista vakcinācijai atrasto mājdzīvnieku, vakcīnu un veterinārārsta apmeklējumu.
    @vaccination.pet = pet if pet
    @vaccination.vaccine = vaccine if vaccine
    @vaccination.vet_visit = vet_visit if vet_visit

    # Pievieno kļūdu paziņojumus, ja kāds no izvēlētajiem ierakstiem nav atrasts
    # vai lietotājam nav tiesību tam piekļūt.
    @vaccination.errors.add(:pet, "nav atrasts vai tev nepieder") unless pet
    @vaccination.errors.add(:vaccine, "nav atrasta") unless vaccine
    @vaccination.errors.add(:vet_visit, "nav atrasts vai tev nepieder") unless vet_visit

    # Pārbauda, vai veterinārārsta apmeklējums ir saistīts ar izvēlēto mājdzīvnieku.
    if pet && vet_visit && pet.id != vet_visit.pet_id
      @vaccination.errors.add(
        :vet_visit,
        "jābūt saistītam ar izvēlēto mājdzīvnieku"
      )
    end

    # Ja ir atrastas kļūdas, ielādē formas izvēlnēm nepieciešamos datus un atkārtoti parāda vakcinācijas pievienošanas formu.
    if @vaccination.errors.any?
      load_form_collections
      render :new, status: :unprocessable_entity

      # Ja kļūdu nav, mēģina saglabāt jauno vakcinācijas ierakstu.
    elsif @vaccination.save
      # Pēc veiksmīgas saglabāšanas atgriež lietotāju vakcināciju sarakstā.
      redirect_to vaccinations_path,
                  notice: "Vakcinācija veiksmīgi pievienota!"

      # Ja saglabāšana neizdodas, atkārtoti ielādē formas datus un parāda formu ar kļūdu paziņojumiem.
    else
      load_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    # Atrod dzēšamo vakcinācijas ierakstu, pārbaudot, vai tas ir saistīts ar pašreizējā lietotāja mājdzīvnieku.
    @vaccination = Vaccination
                     .joins(:pet)
                     .where(pets: { user_id: current_user.id })
                     .find(params[:id])

    # Dzēš izvēlēto vakcinācijas ierakstu.
    @vaccination.destroy

    # Pēc dzēšanas atgriež lietotāju vakcināciju sarakstā.
    redirect_to vaccinations_path,
                notice: "Vakcinācija veiksmīgi dzēsta!"
  end

  private

  def vaccination_params
    params.require(:vaccination).permit(
      :pet_id,
      :vaccine_id,
      :vet_visit_id,
      :clinic,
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