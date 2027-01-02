class VetVisitReminderService
  def self.call
    new.call
  end

  def call
    configuration = SystemConfiguration.find_by(
      name: "vaccination_reminder_days"
    )

    reminder_days = Integer(configuration&.value, exception: false) || 0

    # Ja atgādinājumu termiņš ir 0, atgādinājumi netiek veidoti.
    return if reminder_days <= 0

    start_date = Date.current
    end_date = start_date + reminder_days.days

    # Atlasa plānotos apmeklējumus no šodienas līdz noteiktajam termiņam.
    VetVisit.includes(:pet)
            .where(visit_date: start_date..end_date, status: "Plānots")
            .find_each do |vet_visit|
      pet = vet_visit.pet
      user = pet.user

      message = "Tuvumā veterinārārsta apmeklējums mājdzīvniekam #{pet.name}."

      # Pārbauda, vai paziņojums jau izveidots tieši par šo apmeklējuma datumu.
      next if Notification.exists?(
        user: user,
        vet_visit: vet_visit,
        event_date: vet_visit.visit_date
      )

      Notification.create!(
        user: user,
        pet: pet,
        vet_visit: vet_visit,
        event_date: vet_visit.visit_date,
        title: "Veterinārārsta apmeklējuma atgādinājums",
        type: "vet_visit",
        sent_at: Time.current,
        message: message
      )

    rescue StandardError => e
      Rails.logger.error(
        "Neizdevās izveidot apmeklējuma atgādinājumu " \
          "(apmeklējums #{vet_visit.id}): #{e.message}"
      )
    end
  end
end