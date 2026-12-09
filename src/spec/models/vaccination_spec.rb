require 'rails_helper'

RSpec.describe Vaccination, type: :model do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:vaccine) { create(:vaccine) }
  let(:vet_visit) { create(:vet_visit, pet: pet) }

  let(:vaccination) do
    create(
      :vaccination,
      pet: pet,
      vaccine: vaccine,
      vet_visit: vet_visit
    )
  end

  describe "atgādinājumu dzēšana pēc datuma maiņas" do
    it "dzēš nelasītu paziņojumu" do
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vaccination: vaccination,
        read: false
      )

      vaccination.update!(next_vaccination_date: Date.current + 2.years)

      expect(Notification.exists?(notification.id)).to be(false)
    end

    it "saglabā izlasītu paziņojumu" do
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vaccination: vaccination,
        read: true
      )

      vaccination.update!(next_vaccination_date: Date.current + 2.years)

      expect(Notification.exists?(notification.id)).to be(true)
    end

    it "nedzēš paziņojumus, ja mainās tikai piezīmes" do
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vaccination: vaccination,
        read: false
      )

      vaccination.update!(notes: "Atjaunotas piezīmes")

      expect(Notification.exists?(notification.id)).to be(true)
    end
  end

  describe "paziņojumu dzēšana pēc vakcinācijas dzēšanas" do
    it "dzēš nelasītu paziņojumu" do
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vaccination: vaccination,
        read: false
      )

      vaccination.destroy!

      expect(Notification.exists?(notification.id)).to be(false)
    end

    it "saglabā izlasītu paziņojumu" do
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vaccination: vaccination,
        read: true
      )

      vaccination.destroy!

      expect(Notification.exists?(notification.id)).to be(true)
      expect(notification.reload.vaccination_id).to be_nil
    end
  end
end