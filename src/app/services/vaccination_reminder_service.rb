class VaccinationReminderService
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

    # Atlasa vakcinācijas no šodienas līdz noteiktajam termiņam.
    vaccinations = Vaccination
                     .includes(:pet)
                     .where(next_vaccination_date: start_date..end_date)

    vaccinations.find_each do |vaccination|
      create_notification(vaccination)
    rescue StandardError => e
      Rails.logger.error(
        "Neizdevās izveidot vakcinācijas atgādinājumu " \
          "(vakcinācija #{vaccination.id}): #{e.message}"
      )
    end
  end

  private

  def create_notification(vaccination)
    user = vaccination.pet.user

    message = "Tuvumā nākamā vakcinācija mājdzīvniekam #{vaccination.pet.name}."

    # Pārbauda, vai paziņojums jau izveidots tieši par šo vakcinācijas datumu.
    return if Notification.exists?(
      user: user,
      vaccination: vaccination,
      event_date: vaccination.next_vaccination_date
    )

    Notification.create!(
      user: user,
      pet: vaccination.pet,
      vaccination: vaccination,
      event_date: vaccination.next_vaccination_date,
      title: "Vakcinācijas atgādinājums",
      type: "vaccination",
      sent_at: Time.current,
      message: message
    )
  end
end