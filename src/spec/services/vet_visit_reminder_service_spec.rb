require "rails_helper"

include ActiveSupport::Testing::TimeHelpers

RSpec.describe VetVisitReminderService, type: :service do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }

  let!(:vet_visit) do
    create(
      :vet_visit,
      pet: pet,
      visit_date: Date.current + 3.days,
      status: "Plānots"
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
    it "izveido paziņojumu par plānotu apmeklējumu noteiktajā periodā" do
      expect {
        described_class.call
      }.to change(Notification, :count).by(1)

      notification = Notification.last

      expect(notification.user).to eq(user)
      expect(notification.vet_visit).to eq(vet_visit)
      expect(notification.event_date).to eq(vet_visit.visit_date)
      expect(notification.read).to be(false)
    end

    it "neizveido dublētu paziņojumu" do
      described_class.call

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end

    it "neizveido paziņojumu par apmeklējumu, kas ir pagātnē" do
      vet_visit.update!(
        visit_date: Date.current - 1.day,
        status: "Noticis"
      )

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end

    it "neizveido paziņojumus, ja atgādinājumu termiņš ir 0" do
      SystemConfiguration.find_by!(
        name: "vaccination_reminder_days"
      ).update!(value: "0")

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end

    it "izveido vienu atgādinājumu arī pēc atkārtotas izpildes" do
      expect { 2.times { described_class.call } }.to change(Notification, :count).by(1)
    end

    it "pēc datuma maiņas izveido jaunu atgādinājumu" do
      SystemConfiguration.find_or_initialize_by(name: "vaccination_reminder_days").update!(value: "3")
      visit = create(:vet_visit, visit_date: Date.current + 2.days, status: "Plānots")
      described_class.call
      visit.update!(visit_date: Date.current + 3.days)

      expect { described_class.call }.to change(Notification, :count).by(1)
    end

    it "pēc pusnakts Rīgā ļauj šodienas apmeklējumu atzīmēt kā notikušu" do
      travel_to Time.utc(2027, 1, 1, 22, 30) do
        expect(build(:vet_visit, visit_date: Date.new(2027, 1, 2), status: "Noticis")).to be_valid
      end
    end
  end
end