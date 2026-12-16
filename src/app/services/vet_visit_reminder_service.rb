class VetVisitReminderService
  def self.call
    new.call
  end

  def call
    configuration = SystemConfiguration.find_by(
      name: "vaccination_reminder_days"
    )

    reminder_days = Integer(configuration&.value, exception: false) || 0

    return if reminder_days <= 0

    target_date = Date.current + reminder_days.days

    VetVisit.includes(:pet)
            .where(visit_date: target_date, status: "Plānots")
            .find_each do |vet_visit|
      pet = vet_visit.pet
      user = pet.user

      message = "Tuvumā veterinārārsta apmeklējums mājdzīvniekam #{pet.name}."

      next if Notification.exists?(
        user: user,
        vet_visit: vet_visit,
        message: message
      )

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