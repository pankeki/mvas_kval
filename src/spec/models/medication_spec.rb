require 'rails_helper'

RSpec.describe Medication, type: :model do
  describe "validācijas" do
    it "ir derīgs ar korektu nosaukumu" do
      expect(build(:medication)).to be_valid
    end

    it "nepieciešams nosaukums" do
      expect(build(:medication, name: nil)).not_to be_valid
    end

    it "nepieņem tukšu nosaukumu" do
      expect(build(:medication, name: "")).not_to be_valid
    end

    it "nepieņem nosaukumu, kas garāks par 150 rakstzīmēm" do
      expect(build(:medication, name: "A" * 151)).not_to be_valid
    end

    it "nepieņem atkārtotu nosaukumu" do
      create(:medication, name: "Paracetamols")

      expect(
        build(:medication, name: "Paracetamols")
      ).not_to be_valid
    end

    it "nepieņem nosaukumu, kas atšķiras tikai ar lielajiem un mazajiem burtiem" do
      create(:medication, name: "Paracetamols")

      expect(
        build(:medication, name: "PARACETAMOLS")
      ).not_to be_valid
    end

    it "pieļauj tukšu aprakstu" do
      expect(build(:medication, description: "")).to be_valid
    end

    it "pieļauj nenorādītu aprakstu" do
      expect(build(:medication, description: nil)).to be_valid
    end

    it "nepieņem aprakstu, kas garāks par 1000 rakstzīmēm" do
      expect(
        build(:medication, description: "A" * 1001)
      ).not_to be_valid
    end
  end

  describe "saistības ar medikamentu kursiem" do
    it "neļauj dzēst medikamentu, ja tas tiek izmantots kursā" do
      user = create(:user)
      pet = create(:pet, user: user)
      medication = create(:medication)

      create(
        :medication_course,
        pet: pet,
        medication: medication
      )

      expect(medication.destroy).to be(false)
      expect(Medication.exists?(medication.id)).to be(true)
      expect(medication.errors[:base]).not_to be_empty
    end

    it "ļauj dzēst medikamentu, ja tas netiek izmantots nevienā kursā" do
      medication = create(:medication)

      expect(medication.destroy).to be_truthy
      expect(Medication.exists?(medication.id)).to be(false)
    end
  end
end