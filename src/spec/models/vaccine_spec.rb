require 'rails_helper'

RSpec.describe Vaccine, type: :model do
  describe "validācijas" do
    it "ir derīga ar korektu nosaukumu" do
      expect(build(:vaccine)).to be_valid
    end

    it "nepieciešams nosaukums" do
      expect(build(:vaccine, name: nil)).not_to be_valid
    end

    it "nepieņem tukšu nosaukumu" do
      expect(build(:vaccine, name: "")).not_to be_valid
    end

    it "nepieņem nosaukumu, kas garāks par 150 rakstzīmēm" do
      expect(build(:vaccine, name: "A" * 151)).not_to be_valid
    end

    it "nepieņem atkārtotu nosaukumu" do
      create(:vaccine, name: "Rabis")

      expect(build(:vaccine, name: "Rabis")).not_to be_valid
    end

    it "nepieņem nosaukumu, kas atšķiras tikai ar lielajiem un mazajiem burtiem" do
      create(:vaccine, name: "Rabis")

      expect(build(:vaccine, name: "RABIS")).not_to be_valid
    end

    it "pieļauj tukšu aprakstu" do
      expect(build(:vaccine, description: "")).to be_valid
    end

    it "pieļauj nenorādītu aprakstu" do
      expect(build(:vaccine, description: nil)).to be_valid
    end

    it "nepieņem aprakstu, kas garāks par 1000 rakstzīmēm" do
      expect(build(:vaccine, description: "A" * 1001)).not_to be_valid
    end
  end

  describe "nosaukuma normalizēšana" do
    it "noņem atstarpes nosaukuma sākumā un beigās" do
      vaccine = build(:vaccine, name: "  Rabis  ")

      vaccine.valid?

      expect(vaccine.name).to eq("Rabis")
    end

    it "saglabā nosaukumu bez liekām atstarpēm" do
      vaccine = build(:vaccine, name: "Rabis")

      vaccine.valid?

      expect(vaccine.name).to eq("Rabis")
    end
  end

  describe "saistības ar vakcinācijām" do
    it "neļauj dzēst vakcīnu, ja tā tiek izmantota vakcinācijā" do
      user = create(:user)
      pet = create(:pet, user: user)
      vaccine = create(:vaccine)
      vet_visit = create(:vet_visit, pet: pet)

      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      expect(vaccine.destroy).to be(false)
      expect(Vaccine.exists?(vaccine.id)).to be(true)
      expect(vaccine.errors[:base]).not_to be_empty
    end

    it "ļauj dzēst vakcīnu, ja tā netiek izmantota vakcinācijās" do
      vaccine = create(:vaccine)

      expect(vaccine.destroy).to be_truthy
      expect(Vaccine.exists?(vaccine.id)).to be(false)
    end
  end
end