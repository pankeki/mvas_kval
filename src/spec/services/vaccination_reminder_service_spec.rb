require "rails_helper"

RSpec.describe VaccinationReminderService, type: :service do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:vaccine) { create(:vaccine) }
  let(:vet_visit) do
    create(
      :vet_visit,
      pet: pet,
      visit_date: Date.current - 2.days,
      status: "Noticis"
    )
  end

  let!(:vaccination) do
    create(
      :vaccination,
      pet: pet,
      vaccine: vaccine,
      vet_visit: vet_visit,
      vaccination_date: Date.current - 1.day,
      next_vaccination_date: Date.current + 3.days
    )
  end

  before do
    create(
      :system_configuration,
      name: "vaccination_reminder_days",
      value: "3"
    )
  end

  describe ".call" do
    it "izveido paziņojumu, ja vakcinācija paredzēta pēc konfigurācijā norādītā dienu skaita" do
      expect {
        described_class.call
      }.to change(Notification, :count).by(1)

      notification = Notification.last

      expect(notification.user).to eq(user)
      expect(notification.vaccination).to eq(vaccination)
      expect(notification.read).to be(false)
    end

    it "neizveido dublētu paziņojumu" do
      described_class.call

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end

    it "neizveido paziņojumu, ja vakcinācijas datums neatbilst atgādinājuma nosacījumam" do
      vaccination.update!(next_vaccination_date: Date.current + 5.days)

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end
  end
end