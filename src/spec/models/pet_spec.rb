require 'rails_helper'

RSpec.describe Pet, type: :model do
  let(:user) { create(:user) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      expect(build(:pet, user: user)).to be_valid
    end

    it "nepieciešams vārds" do
      expect(build(:pet, user: user, name: nil)).not_to be_valid
    end

    it "nepieciešama suga" do
      expect(build(:pet, user: user, species: nil)).not_to be_valid
    end

    it "pieņem visas atļautās sugas" do
      ["Suns", "Kaķis", "Cits"].each do |species|
        expect(build(:pet, user: user, species: species)).to be_valid
      end
    end

    it "nepieņem neatļautu sugu" do
      expect(build(:pet, user: user, species: "Putns")).not_to be_valid
    end

    it "nepieņem vārdu, kas garāks par 150 rakstzīmēm" do
      expect(build(:pet, user: user, name: "A" * 151)).not_to be_valid
    end

    it "nepieņem šķirni, kas garāka par 100 rakstzīmēm" do
      expect(build(:pet, user: user, breed: "A" * 101)).not_to be_valid
    end

    it "pieļauj tukšu šķirni" do
      expect(build(:pet, user: user, breed: "")).to be_valid
    end

    it "pieņem visas atļautās dzimuma vērtības" do
      ["tēviņš", "mātīte", "nav norādīts"].each do |gender|
        expect(build(:pet, user: user, gender: gender)).to be_valid
      end
    end

    it "pieļauj nenorādītu dzimumu" do
      expect(build(:pet, user: user, gender: nil)).to be_valid
    end

    it "nepieņem neatļautu dzimumu" do
      expect(build(:pet, user: user, gender: "cits")).not_to be_valid
    end

    it "pieņem šodienas dzimšanas datumu" do
      expect(build(:pet, user: user, birth_date: Date.current)).to be_valid
    end

    it "nepieņem dzimšanas datumu nākotnē" do
      expect(build(:pet, user: user, birth_date: Date.current + 1.day)).not_to be_valid
    end

    it "nepieņem atkārtotu mikročipa numuru" do
      create(:pet, user: user, microchip_number: "123456789012345")

      another_pet = build(
        :pet,
        user: user,
        microchip_number: "123456789012345"
      )

      expect(another_pet).not_to be_valid
    end

    it "pieņem mikročipa numuru ar tieši 15 cipariem" do
      expect(
        build(:pet, user: user, microchip_number: "123456789012345")
      ).to be_valid
    end

    it "nepieņem mikročipa numuru ar mazāk nekā 15 cipariem" do
      expect(
        build(:pet, user: user, microchip_number: "12345678901234")
      ).not_to be_valid
    end

    it "nepieņem mikročipa numuru, kas garāks par 15 cipariem" do
      expect(
        build(:pet, user: user, microchip_number: "1" * 16)
      ).not_to be_valid
    end

    it "nepieņem mikročipa numuru, kurā ir burti" do
      expect(
        build(:pet, user: user, microchip_number: "12345678901234A")
      ).not_to be_valid
    end

    it "pieļauj tukšu mikročipa numuru" do
      expect(build(:pet, user: user, microchip_number: "")).to be_valid
    end
  end

  describe "attēla validācija" do
    it "pieļauj PNG attēlu" do
      pet = build(:pet, user: user)

      pet.image.attach(
        io: StringIO.new("test image"),
        filename: "pet.png",
        content_type: "image/png",
        identify: false
      )

      expect(pet).to be_valid
    end

    it "pieļauj GIF attēlu" do
      pet = build(:pet, user: user)

      pet.image.attach(
        io: StringIO.new("test image"),
        filename: "pet.gif",
        content_type: "image/gif",
        identify: false
      )

      expect(pet).to be_valid
    end

    it "nepieņem failu, kas nav attēls" do
      pet = build(:pet, user: user)

      pet.image.attach(
        io: StringIO.new("test file"),
        filename: "document.txt",
        content_type: "text/plain",
        identify: false
      )

      expect(pet).not_to be_valid
      expect(pet.errors[:image]).to be_present
    end

    it "nepieņem attēlu, kas lielāks par 10 MB" do
      pet = build(:pet, user: user)

      pet.image.attach(
        io: StringIO.new("a" * (10.megabytes + 1)),
        filename: "large.png",
        content_type: "image/png",
        identify: false
      )

      expect(pet).not_to be_valid
      expect(pet.errors[:image]).to be_present
    end
  end

  describe "saistības" do
    it "dzēš mājdzīvnieka vakcinācijas, dzēšot mājdzīvnieku" do
      pet = create(:pet, user: user)
      vaccination = create(:vaccination, pet: pet)

      pet.destroy!

      expect(Vaccination.exists?(vaccination.id)).to be(false)
    end

    it "dzēš mājdzīvnieka veterinārārsta apmeklējumus, dzēšot mājdzīvnieku" do
      pet = create(:pet, user: user)
      vet_visit = create(:vet_visit, pet: pet)

      pet.destroy!

      expect(VetVisit.exists?(vet_visit.id)).to be(false)
    end

    it "dzēš mājdzīvnieka medikamentu kursus, dzēšot mājdzīvnieku" do
      pet = create(:pet, user: user)
      medication_course = create(:medication_course, pet: pet)

      pet.destroy!

      expect(MedicationCourse.exists?(medication_course.id)).to be(false)
    end
  end
end