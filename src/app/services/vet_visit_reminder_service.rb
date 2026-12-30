class VetVisitReminderService
  # Izsauc veterinārārsta apmeklējumu atgādinājumu izveides procesu.
  def self.call
    new.call
  end

  def call
    # Iegūst konfigurācijā norādīto dienu skaitu, cik dienas pirms plānotā apmeklējuma jāizveido atgādinājums.
    configuration = SystemConfiguration.find_by(
      name: "vaccination_reminder_days"
    )

    # Pārvērš konfigurācijas vērtību skaitlī.
    # Ja vērtība nav norādīta vai nav derīga, izmanto 0.
    reminder_days = Integer(configuration&.value, exception: false) || 0

    # Ja dienu skaits ir 0 vai mazāks, atgādinājumus neveido.
    return if reminder_days <= 0

    # Aprēķina datumu, kurā jāizveido atgādinājums.
    target_date = Date.current + reminder_days.days

    # Atrod plānotos veterinārārsta apmeklējumus norādītajā datumā.
    # Jau notikušie apmeklējumi netiek iekļauti.
    VetVisit.includes(:pet)
            .where(visit_date: target_date, status: "Plānots")
            .find_each do |vet_visit|
      # Iegūst apmeklējumam piesaistīto mājdzīvnieku un tā īpašnieku.
      pet = vet_visit.pet
      user = pet.user

      # Sagatavo paziņojuma tekstu, norādot mājdzīvnieka vārdu.
      message = "Tuvumā veterinārārsta apmeklējums mājdzīvniekam #{pet.name}."

      # Pārbauda, vai šāds paziņojums par apmeklējumu jau nav izveidots.
      # Ja paziņojums eksistē, pāriet pie nākamā apmeklējuma.
      next if Notification.exists?(
        user: user,
        vet_visit: vet_visit,
        message: message
      )

      # Izveido jaunu veterinārārsta apmeklējuma atgādinājuma paziņojumu.
      Notification.create!(
        user: user,
        pet: pet,
        vet_visit: vet_visit,
        title: "Veterinārārsta apmeklējuma atgādinājums",
        type: "vet_visit",
        status: "sent",
        sent_at: Time.current,
        message: message
      )
    end
  end
end