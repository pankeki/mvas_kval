class VaccinationReminderJob < ApplicationJob
  queue_as :default

  def perform
    VaccinationReminderService.call
  end
end