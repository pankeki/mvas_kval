require "rails_helper"

RSpec.describe VaccinationReminderJob, type: :job do
  it "neveido paziņojumus, ja tie ir izslēgti" do
    create(:system_configuration, name: "vaccination_reminder_days", value: "3")
    create(:system_configuration, name: "email_notifications_enabled", value: "false")
    create(:vet_visit, visit_date: Date.current + 2.days, status: "Plānots")

    expect { described_class.perform_now }.not_to change(Notification, :count)
  end
end