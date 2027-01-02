require "rails_helper"

RSpec.describe MedicationCourseReminderService, type: :service do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:medication) { create(:medication, name: "Testa medikaments") }

  let!(:medication_course) do
    create(
      :medication_course,
      pet: pet,
      medication: medication,
      end_date: Date.current + 3.days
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
    it "izveido paziņojumu par medikamentu kursu noteiktajā periodā" do
      expect {
        described_class.call
      }.to change(Notification, :count).by(1)

      notification = Notification.last

      expect(notification.user).to eq(user)
      expect(notification.medication_course).to eq(medication_course)
      expect(notification.event_date).to eq(medication_course.end_date)
      expect(notification.read).to be(false)
    end

    it "neizveido dublētu paziņojumu" do
      described_class.call

      expect {
        described_class.call
      }.not_to change(Notification, :count)
    end

    it "neizveido paziņojumu, ja kursa beigu datums ir ārpus atgādinājuma perioda" do
      medication_course.update!(end_date: Date.current + 5.days)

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

    it "turpina apstrādāt pārējos kursus, ja viena kursa paziņojuma izveide neizdodas" do
      another_medication = create(
        :medication,
        name: "Cits testa medikaments"
      )

      another_course = create(
        :medication_course,
        pet: pet,
        medication: another_medication,
        end_date: Date.current + 3.days
      )

      allow(Notification).to receive(:create!).and_wrap_original do |original, **attributes|
        if attributes[:medication_course] == medication_course
          raise StandardError, "Testa kļūda"
        end

        original.call(**attributes)
      end

      expect {
        described_class.call
      }.to change(Notification, :count).by(1)

      expect(
        Notification.find_by(medication_course: another_course)
      ).to be_present
    end

    it "izveido paziņojumu arī tad, ja mājdzīvnieka vārdā ir 150 rakstzīmes" do
      pet.update!(name: "A" * 150)

      expect {
        described_class.call
      }.to change(Notification, :count).by(1)

      expect(Notification.last.message.length).to be > 100
    end

    it "dzēšot kursu, izdzēš neizlasīto atgādinājumu" do
      SystemConfiguration.find_or_initialize_by(name: "vaccination_reminder_days").update!(value: "3")
      course = create(:medication_course, end_date: Date.current + 2.days)
      described_class.call

      expect { course.destroy }.to change(Notification, :count).by(-1)
    end
  end
end