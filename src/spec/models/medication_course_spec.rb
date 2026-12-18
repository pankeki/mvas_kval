require 'rails_helper'

RSpec.describe MedicationCourse, type: :model do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:medication) { create(:medication) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication
             )).to be_valid
    end

    it "nepieciešama deva" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               dose: nil
             )).not_to be_valid
    end

    it "nepieciešams lietošanas biežums" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               frequency: nil
             )).not_to be_valid
    end

    it "nepieciešams sākuma datums" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               start_date: nil
             )).not_to be_valid
    end

    it "nepieņem devu, kas garāka par 100 rakstzīmēm" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               dose: "A" * 101
             )).not_to be_valid
    end

    it "nepieņem lietošanas biežumu, kas garāks par 150 rakstzīmēm" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               frequency: "A" * 151
             )).not_to be_valid
    end

    it "nepieņem piezīmes, kas garākas par 1000 rakstzīmēm" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               notes: "A" * 1001
             )).not_to be_valid
    end

    it "pieļauj tukšas piezīmes" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               notes: ""
             )).to be_valid
    end

    it "pieļauj neobligātu veterinārārsta apmeklējumu" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               vet_visit: nil
             )).to be_valid
    end

    it "nepieņem beigu datumu pirms sākuma datuma" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               start_date: Date.current,
               end_date: Date.current - 1.day
             )).not_to be_valid
    end

    it "pieļauj vienādus sākuma un beigu datumus" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               start_date: Date.current,
               end_date: Date.current
             )).to be_valid
    end

    it "pieļauj nenorādītu beigu datumu" do
      expect(build(
               :medication_course,
               pet: pet,
               medication: medication,
               start_date: Date.current,
               end_date: nil
             )).to be_valid
    end
  end

  describe "saistības" do
    it "ir saistīts ar mājdzīvnieku" do
      course = build(
        :medication_course,
        pet: nil,
        medication: medication
      )

      expect(course).not_to be_valid
    end

    it "ir saistīts ar medikamentu" do
      course = build(
        :medication_course,
        pet: pet,
        medication: nil
      )

      expect(course).not_to be_valid
    end
  end
end