class MedicationCourseReminderService
  # Izsauc atgādinājumu izveides procesu.
  def self.call
    new.call
  end

  def call
    # Iegūst sistēmas konfigurācijā norādīto dienu skaitu, cik dienas pirms kursa beigām jāizveido atgādinājums.
    configuration = SystemConfiguration.find_by(
      name: "vaccination_reminder_days"
    )

    # Pārvērš konfigurācijas vērtību skaitlī.
    # Ja vērtība nav norādīta vai nav derīga, izmanto 0.
    reminder_days = Integer(configuration&.value, exception: false) || 0

    # Ja atgādinājumu dienu skaits ir 0 vai mazāks, procesu pārtrauc.
    return if reminder_days <= 0

    # Aprēķina datumu, kurā medikamentu kursam jātuvojas beigām.
    target_date = Date.current + reminder_days.days

    # Atrod medikamentu kursus, kuru beigu datums sakrīt ar aprēķināto datumu.
    # Vienlaikus ielādē saistīto mājdzīvnieku un medikamenta informāciju.
    courses = MedicationCourse
                .includes(:pet, :medication)
                .where(end_date: target_date)

    # Katram atrastajam kursam izveido paziņojumu.
    courses.find_each do |course|
      create_notification(course)
    end
  end

  private

  def create_notification(course)
    # Iegūst kursam piesaistīto mājdzīvnieku un tā īpašnieku.
    pet = course.pet
    user = pet.user

    # Sagatavo paziņojuma tekstu, norādot mājdzīvnieka vārdu.
    message = "Medikamentu lietošanas kurss mājdzīvniekam #{pet.name} tuvojas beigām."

    # Pārbauda, vai šāds paziņojums par konkrēto kursu jau nav izveidots.
    # Tas novērš vienāda paziņojuma atkārtotu izveidi.
    return if Notification.exists?(
      user: user,
      medication_course: course,
      message: message
    )

    # Izveido jaunu paziņojumu par medikamentu kursa tuvošanos beigām.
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