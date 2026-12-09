require 'rails_helper'

RSpec.describe Vaccine, type: :model do
  describe "validācijas" do
    it "ir derīga ar nosaukumu" do
      vaccine = build(:vaccine)

      expect(vaccine).to be_valid
    end

    it "nav derīga bez nosaukuma" do
      vaccine = build(:vaccine, name: nil)

      expect(vaccine).not_to be_valid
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
  end
end