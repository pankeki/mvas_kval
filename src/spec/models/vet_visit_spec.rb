require 'rails_helper'

RSpec.describe VetVisit, type: :model do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      expect(build(:vet_visit, pet: pet)).to be_valid
    end

    it "nepieciešams apmeklējuma datums" do
      expect(build(:vet_visit, pet: pet, visit_date: nil)).not_to be_valid
    end

    it "pieņem statusu Plānots" do
      expect(build(:vet_visit, pet: pet, status: "Plānots")).to be_valid
    end

    it "pieņem statusu Noticis" do
      expect(build(:vet_visit, pet: pet, status: "Noticis")).to be_valid
    end

    it "nepieciešams apmeklējuma statuss" do
      expect(build(:vet_visit, pet: pet, status: nil)).not_to be_valid
    end

    it "nepieņem neatļautu statusu" do
      expect(build(:vet_visit, pet: pet, status: "Atcelts")).not_to be_valid
    end

    it "pieļauj tukšu veterinārārsta vārdu" do
      expect(build(:vet_visit, pet: pet, veterinarian: nil)).to be_valid
    end

    it "pieļauj tukšu klīnikas nosaukumu" do
      expect(build(:vet_visit, pet: pet, clinic: nil)).to be_valid
    end

    it "pieļauj tukšu diagnozi" do
      expect(build(:vet_visit, pet: pet, diagnosis: "")).to be_valid
    end

    it "pieļauj tukšu ārstēšanas aprakstu" do
      expect(build(:vet_visit, pet: pet, treatment: "")).to be_valid
    end

    it "pieļauj tukšas piezīmes" do
      expect(build(:vet_visit, pet: pet, notes: "")).to be_valid
    end

    it "nepieņem veterinārārsta vārdu, kas garāks par 150 rakstzīmēm" do
      expect(build(:vet_visit, pet: pet, veterinarian: "A" * 151)).not_to be_valid
    end

    it "nepieņem klīnikas nosaukumu, kas garāks par 150 rakstzīmēm" do
      expect(build(:vet_visit, pet: pet, clinic: "A" * 151)).not_to be_valid
    end

    it "nepieņem diagnozi, kas garāka par 150 rakstzīmēm" do
      expect(build(:vet_visit, pet: pet, diagnosis: "A" * 151)).not_to be_valid
    end

    it "nepieņem ārstēšanas aprakstu, kas garāks par 150 rakstzīmēm" do
      expect(build(:vet_visit, pet: pet, treatment: "A" * 151)).not_to be_valid
    end

    it "nepieņem piezīmes, kas garākas par 1000 rakstzīmēm" do
      expect(build(:vet_visit, pet: pet, notes: "A" * 1001)).not_to be_valid
    end
  end

  describe "atgādinājumu dzēšana" do
    it "dzēš nelasītu paziņojumu, kad apmeklējuma statuss kļūst Noticis" do
      vet_visit = create(:vet_visit, pet: pet, status: "Plānots")
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vet_visit: vet_visit,
        read: false
      )

      vet_visit.update!(status: "Noticis")

      expect(Notification.exists?(notification.id)).to be(false)
    end

    it "saglabā izlasītu paziņojumu, kad apmeklējuma statuss kļūst Noticis" do
      vet_visit = create(:vet_visit, pet: pet, status: "Plānots")
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vet_visit: vet_visit,
        read: true
      )

      vet_visit.update!(status: "Noticis")

      expect(Notification.exists?(notification.id)).to be(true)
    end

    it "nedzēš paziņojumu, ja mainās tikai piezīmes" do
      vet_visit = create(:vet_visit, pet: pet, status: "Plānots")
      notification = create(
        :notification,
        user: user,
        pet: pet,
        vet_visit: vet_visit,
        read: false
      )

      vet_visit.update!(notes: "Atjaunotas piezīmes")

      expect(Notification.exists?(notification.id)).to be(true)
    end
  end

  describe "saistību dzēšana" do
    it "dzēš saistītās vakcinācijas, dzēšot apmeklējumu" do
      vet_visit = create(:vet_visit, pet: pet)
      vaccination = create(
        :vaccination,
        pet: pet,
        vaccine: create(:vaccine),
        vet_visit: vet_visit
      )

      vet_visit.destroy!

      expect(Vaccination.exists?(vaccination.id)).to be(false)
    end

    it "saglabā medikamentu kursu, dzēšot apmeklējumu" do
      vet_visit = create(:vet_visit, pet: pet)
      medication_course = create(
        :medication_course,
        pet: pet,
        vet_visit: vet_visit
      )

      vet_visit.destroy!

      expect(MedicationCourse.exists?(medication_course.id)).to be(true)
      expect(medication_course.reload.vet_visit_id).to be_nil
    end
  end
end