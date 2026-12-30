class VaccinationReminderService
  # Izsauc vakcinācijas atgādinājumu izveides procesu.
  def self.call
    new.call
  end

  def call
    # Iegūst konfigurācijā norādīto dienu skaitu, cik dienas pirms nākamās vakcinācijas jāizveido atgādinājums.
    configuration = SystemConfiguration.find_by(name: "vaccination_reminder_days")
    reminder_days = Integer(configuration&.value, exception: false) || 0

    # Ja dienu skaits ir 0 vai vērtība nav derīga, atgādinājumus neveido.
    return if reminder_days <= 0

    # Aprēķina datumu, kurā paredzēts izveidot atgādinājumu.
    target_date = Date.current + reminder_days.days

    # Atrod vakcinācijas, kurām nākamās vakcinācijas datums sakrīt ar aprēķināto datumu, un ielādē saistīto mājdzīvnieku informāciju.
    vaccinations = Vaccination
                     .includes(:pet)
                     .where(next_vaccination_date: target_date)

    # Katram atrastajam vakcinācijas ierakstam izveido paziņojumu.
    vaccinations.find_each do |vaccination|
      create_notification(vaccination)
    end
  end

  private

  def create_notification(vaccination)
    # Iegūst mājdzīvnieka īpašnieku.
    user = vaccination.pet.user

    # Sagatavo paziņojuma tekstu, norādot mājdzīvnieka vārdu.
    message = "Tuvumā nākamā vakcinācija mājdzīvniekam #{vaccination.pet.name}."

    # Pārbauda, vai šāds paziņojums par konkrēto vakcināciju jau nav izveidots.
    # Tas novērš viena un tā paša paziņojuma atkārtotu izveidi.
    return if Notification.exists?(
      user: user,
      vaccination: vaccination,
      message: message
    )

    # Izveido jaunu vakcinācijas atgādinājuma paziņojumu.
    Notification.create!(
      user: user,
      pet: vaccination.pet,
      vaccination: vaccination,
      title: "Vakcinācijas atgādinājums",
      type: "vaccination",
      status: "sent",
      sent_at: Time.current,
      message: message
    )
  end
end