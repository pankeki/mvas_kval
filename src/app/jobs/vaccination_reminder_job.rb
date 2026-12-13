class VaccinationReminderJob < ApplicationJob
  queue_as :default

  def perform
    VaccinationReminderService.call
    VetVisitReminderService.call
    MedicationCourseReminderService.call
  end
end