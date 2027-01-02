class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @pets = current_user.pets.order(:name)

    pet_ids = @pets.select(:id)

    # Gaidāmās vakcinācijas
    @upcoming_vaccinations = Vaccination
                               .includes(:pet, :vaccine)
                               .where(pet_id: pet_ids)
                               .latest_per_vaccine
                               .where.not(next_vaccination_date: nil)
                               .where("next_vaccination_date >= ?", Date.current)

    # Gaidāmie veterinārārsta apmeklējumi
    @upcoming_vet_visits = VetVisit
                             .includes(:pet)
                             .where(pet_id: pet_ids)
                             .where(status: "Plānots")
                             .where("visit_date >= ?", Date.current)

    # Apvieno visus tuvākos notikumus
    # Vakcinācijas un vizītes apvieno vienā sarakstā, lai sākumlapā tās varētu kārtot kopā.
    @upcoming_events = []

    @upcoming_vaccinations.each do |vaccination|
      @upcoming_events << {
        icon: "✚",
        title: "#{vaccination.pet.name} — #{vaccination.vaccine.name}",
        description: "Nākamā vakcinācija",
        date: vaccination.next_vaccination_date,
        type: "vaccination"
      }
    end

    @upcoming_vet_visits.each do |visit|
      @upcoming_events << {
        icon: "▣",
        title: "#{visit.pet.name} — veterinārārsta apmeklējums",
        description: [visit.clinic, visit.veterinarian].compact_blank.join(" · "),
        date: visit.visit_date,
        type: "vet_visit"
      }
    end

    # Sakārto pēc tuvākā datuma
    @upcoming_events = @upcoming_events
                         .sort_by { |event| event[:date] }
                         .first(5)

    # Dashboard statistika
    @total_vet_visits = VetVisit.where(pet_id: pet_ids).count
    @upcoming_vaccination_count = @upcoming_vaccinations.count
    @upcoming_event_count = @upcoming_events.count
  end
end