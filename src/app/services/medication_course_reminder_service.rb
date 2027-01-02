class MedicationCourseReminderService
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

    # Atlasa medikamentu kursus, kuru beigu datums ir noteiktajā periodā.
    courses = MedicationCourse
                .includes(:pet, :medication)
                .where(end_date: start_date..end_date)

    courses.find_each do |course|
      begin
        create_notification(course)
      rescue StandardError => e
        # Viena kursa kļūda nedrīkst apturēt pārējo kursu apstrādi.
        Rails.logger.error(
          "Neizdevās izveidot medikamentu kursa atgādinājumu " \
            "(kurss #{course.id}): #{e.message}"
        )
      end
    end
  end

  private

  def create_notification(course)
    pet = course.pet
    user = pet.user

    message = "Medikamentu lietošanas kurss mājdzīvniekam #{pet.name} tuvojas beigām."

    # Pārbauda, vai paziņojums jau izveidots tieši par šo kursa beigu datumu.
    return if Notification.exists?(
      user: user,
      medication_course: course,
      event_date: course.end_date
    )

    Notification.create!(
      user: user,
      pet: pet,
      medication_course: course,
      event_date: course.end_date,
      title: "Medikamentu kursa atgādinājums",
      type: "medication_course",
      sent_at: Time.current,
      message: message
    )
  end
end