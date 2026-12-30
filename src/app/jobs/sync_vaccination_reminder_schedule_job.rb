class SyncVaccinationReminderScheduleJob < ApplicationJob
  # Norāda, ka uzdevums tiek ievietots noklusējuma darbu rindā.
  queue_as :default

  def perform
    # Atrod sistēmas konfigurācijas ierakstu,
    # kurā norādīts paziņojumu pārbaudes intervāls minūtēs.
    configuration = SystemConfiguration.find_by(
      name: "event_check_interval_minutes"
    )

    # Iegūst konfigurācijā norādīto intervālu.
    # Ja vērtība nav derīgs vesels skaitlis, izmanto 60 minūtes.
    interval = Integer(configuration&.value, exception: false) || 60

    # Pārbauda, vai intervāls ir robežās no 1 līdz 60 minūtēm.
    # Ja tas neatbilst noteiktajām robežām, izmanto 60 minūtes.
    interval = 60 unless (1..60).cover?(interval)

    # Izveido uzdevuma atslēgu, kurā iekļauts izvēlētais intervāls.
    task_key = "vaccination_reminders_#{interval}"

    # Iegūst visu dinamisko vakcinācijas atgādinājumu uzdevumu atslēgas.
    existing_keys = SolidQueue::RecurringTask.dynamic
                                             .where("key LIKE ?", "vaccination_reminders%")
                                             .pluck(:key)

    # Noņem iepriekšējos uzdevumus, kuru intervāls vairs neatbilst konfigurācijai.
    existing_keys.each do |key|
      SolidQueue.unschedule_recurring_task(key) unless key == task_key
    end

    # Ja uzdevums ar nepieciešamo intervālu jau ir ieplānots, pārtrauc izpildi.
    return if SolidQueue::RecurringTask.dynamic.exists?(key: task_key)

    # Sagatavo uzdevuma izpildes grafiku.
    # Ja intervāls ir 60 minūtes, uzdevums tiek izpildīts katras stundas sākumā.
    # Pārējos gadījumos tas tiek izpildīts norādītajam minūšu intervālam.
    schedule = interval == 60 ? "0 * * * *" : "*/#{interval} * * * *"

    # Ieplāno regulāru vakcinācijas atgādinājumu pārbaudes uzdevumu.
    SolidQueue.schedule_recurring_task(
      task_key,
      class: "VaccinationReminderJob",
      schedule: schedule
    )
  end
end