class VaccinationReminderJob < ApplicationJob
  queue_as :default

  def perform
    # ja administrators paziņojumus ir izslēdzis, neko neveidojam
    return if SystemConfiguration.find_by(name: "email_notifications_enabled")&.value == "false"

    VaccinationReminderService.call
    VetVisitReminderService.call
    MedicationCourseReminderService.call
  end
end