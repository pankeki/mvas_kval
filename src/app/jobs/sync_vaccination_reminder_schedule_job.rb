class SyncVaccinationReminderScheduleJob < ApplicationJob
  queue_as :default

  def perform
    configuration = SystemConfiguration.find_by(
      name: "event_check_interval_minutes"
    )

    interval = Integer(configuration&.value, exception: false) || 60
    interval = 60 unless (1..60).cover?(interval)

    task_key = "vaccination_reminders_#{interval}"

    existing_keys = SolidQueue::RecurringTask.dynamic
                                             .where("key LIKE ?", "vaccination_reminders%")
                                             .pluck(:key)

    existing_keys.each do |key|
      SolidQueue.unschedule_recurring_task(key) unless key == task_key
    end

    return if SolidQueue::RecurringTask.dynamic.exists?(key: task_key)

    schedule = interval == 60 ? "0 * * * *" : "*/#{interval} * * * *"

    SolidQueue.schedule_recurring_task(
      task_key,
      class: "VaccinationReminderJob",
      schedule: schedule
    )
  end
end