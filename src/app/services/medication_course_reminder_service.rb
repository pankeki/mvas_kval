class MedicationCourseReminderService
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

    courses = MedicationCourse
                .includes(:pet, :medication)
                .where(end_date: target_date)

    courses.find_each do |course|
      create_notification(course)
    end
  end

  private

  def create_notification(course)
    pet = course.pet
    user = pet.user

    message = "Medikamentu lietošanas kurss mājdzīvniekam #{pet.name} tuvojas beigām."

    return if Notification.exists?(
      user: user,
      medication_course: course,
      message: message
    )

    Notification.create!(
      user: user,
      pet: pet,
      medication_course: course,
      title: "Medikamentu kursa atgādinājums",
      type: "medication_course",
      status: "sent",
      sent_at: Time.current,
      message: message
    )
  end
end