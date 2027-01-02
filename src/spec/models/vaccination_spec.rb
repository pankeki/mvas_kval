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

  describe "validācijas" do
    it "ir derīga ar korektiem datiem" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit
             )).to be_valid
    end

    it "nepieciešams vakcinācijas datums" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               vaccination_date: nil
             )).not_to be_valid
    end

    it "pieņem vakcinācijas datumu nākotnē" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               vaccination_date: Date.current + 1.day
             )).to be_valid
    end

    it "pieņem nākamo vakcinācijas datumu, kas ir vēlāk" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               vaccination_date: Date.current,
               next_vaccination_date: Date.current + 1.day
             )).to be_valid
    end

    it "nepieņem nākamo vakcinācijas datumu, kas sakrīt ar vakcinācijas datumu" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               vaccination_date: Date.current,
               next_vaccination_date: Date.current
             )).not_to be_valid
    end

    it "nepieņem nākamo vakcinācijas datumu, kas ir agrāk" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               vaccination_date: Date.current,
               next_vaccination_date: Date.current - 1.day
             )).not_to be_valid
    end

    it "pieļauj nenorādītu nākamās vakcinācijas datumu" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               next_vaccination_date: nil
             )).to be_valid
    end

    it "nepieņem klīnikas nosaukumu, kas garāks par 150 rakstzīmēm" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               clinic: "A" * 151
             )).not_to be_valid
    end

    it "pieļauj tukšu klīnikas nosaukumu" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               clinic: ""
             )).to be_valid
    end

    it "nepieņem piezīmes, kas garākas par 1000 rakstzīmēm" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               notes: "A" * 1001
             )).not_to be_valid
    end

    it "pieļauj tukšas piezīmes" do
      expect(build(
               :vaccination,
               pet: pet,
               vaccine: vaccine,
               vet_visit: vet_visit,
               notes: ""
             )).to be_valid
    end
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