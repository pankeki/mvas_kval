require 'rails_helper'

RSpec.describe Pet, type: :model do
  let(:user) { create(:user) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      pet = build(:pet, user: user)

      expect(pet).to be_valid
    end

    it "nepieciešams vārds" do
      pet = build(:pet, user: user, name: nil)

      expect(pet).not_to be_valid
    end

    it "nepieciešama suga" do
      pet = build(:pet, user: user, species: nil)

      expect(pet).not_to be_valid
    end

    it "nepieņem vārdu, kas garāks par 100 rakstzīmēm" do
      pet = build(:pet, user: user, name: "A" * 101)

      expect(pet).not_to be_valid
    end

    it "nepieņem neatļautu dzimumu" do
      pet = build(:pet, user: user, gender: "cits")

      expect(pet).not_to be_valid
    end

    it "pieņem tikai šodienas vai agrāku dzimšanas datumu" do
      pet = build(:pet, user: user, birth_date: Date.current + 1.day)

      expect(pet).not_to be_valid
    end

    it "pieļauj tukšu šķirni" do
      pet = build(:pet, user: user, breed: "")

      expect(pet).to be_valid
    end

    it "nepieņem atkārtotu mikročipa numuru" do
      create(:pet, user: user, microchip_number: "123456789")

      another_pet = build(
        :pet,
        user: user,
        microchip_number: "123456789"
      )

      expect(another_pet).not_to be_valid
    end
  end
end