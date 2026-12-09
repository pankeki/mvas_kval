require 'rails_helper'

RSpec.describe Medication, type: :model do
  describe "validācijas" do
    it "ir derīgs ar nosaukumu" do
      medication = build(:medication)

      expect(medication).to be_valid
    end

    it "nav derīgs bez nosaukuma" do
      medication = build(:medication, name: nil)

      expect(medication).not_to be_valid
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
  end
end

