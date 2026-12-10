class VaccinationReminderService
  def self.call
    new.call
  end

  def call
    configuration = SystemConfiguration.find_by(name: "vaccination_reminder_days")
    reminder_days = Integer(configuration&.value, exception: false) || 0

    return if reminder_days <= 0

    target_date = Date.current + reminder_days.days

    vaccinations = Vaccination
                     .includes(:pet)
                     .where(next_vaccination_date: target_date)

    vaccinations.find_each do |vaccination|
      create_notification(vaccination)
    end
  end

  private

  def create_notification(vaccination)
    user = vaccination.pet.user

    return if Notification.exists?(
      user: user,
      vaccination: vaccination,
      message: "Tuvumā nākamā vakcinācija mājdzīvniekam #{vaccination.pet.name}."
    )

    Notification.create!(
      user: user,
      pet: vaccination.pet,
      vaccination: vaccination,
      message: "Tuvumā nākamā vakcinācija mājdzīvniekam #{vaccination.pet.name}."
    )
  end
end