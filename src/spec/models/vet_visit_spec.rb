require 'rails_helper'

RSpec.describe VetVisit, type: :model do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      vet_visit = build(:vet_visit, pet: pet)

      expect(vet_visit).to be_valid
    end

    it "nepieciešams apmeklējuma datums" do
      vet_visit = build(:vet_visit, pet: pet, visit_date: nil)

      expect(vet_visit).not_to be_valid
    end

    it "nepieciešams veterinārārsta vārds" do
      vet_visit = build(:vet_visit, pet: pet, veterinarian: nil)

      expect(vet_visit).not_to be_valid
    end

    it "nepieciešams klīnikas nosaukums" do
      vet_visit = build(:vet_visit, pet: pet, clinic: nil)

      expect(vet_visit).not_to be_valid
    end

    it "nepieņem veterinārārsta vārdu, kas garāks par 150 rakstzīmēm" do
      vet_visit = build(:vet_visit, pet: pet, veterinarian: "A" * 151)

      expect(vet_visit).not_to be_valid
    end

    it "pieļauj tukšu diagnozi" do
      vet_visit = build(:vet_visit, pet: pet, diagnosis: "")

      expect(vet_visit).to be_valid
    end

    it "nepieņem piezīmes, kas garākas par 1000 rakstzīmēm" do
      vet_visit = build(:vet_visit, pet: pet, notes: "A" * 1001)

      expect(vet_visit).not_to be_valid
    end
  end

  describe "saistību dzēšana" do
    it "dzēš saistītās vakcinācijas, dzēšot apmeklējumu" do
      vaccine = create(:vaccine)

      vaccination = create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: create(:vet_visit, pet: pet)
      )

      vet_visit = vaccination.vet_visit

      vet_visit.destroy!

      expect(Vaccination.exists?(vaccination.id)).to be(false)
    end
  end
end