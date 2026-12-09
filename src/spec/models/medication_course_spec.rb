require 'rails_helper'

RSpec.describe MedicationCourse, type: :model do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:medication) { create(:medication) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      course = build(
        :medication_course,
        pet: pet,
        medication: medication
      )

      expect(course).to be_valid
    end

    it "nepieciešama deva" do
      course = build(:medication_course, pet: pet, medication: medication, dose: nil)

      expect(course).not_to be_valid
    end

    it "nepieciešams lietošanas biežums" do
      course = build(:medication_course, pet: pet, medication: medication, frequency: nil)

      expect(course).not_to be_valid
    end

    it "nepieciešams sākuma datums" do
      course = build(:medication_course, pet: pet, medication: medication, start_date: nil)

      expect(course).not_to be_valid
    end

    it "nepieņem beigu datumu pirms sākuma datuma" do
      course = build(
        :medication_course,
        pet: pet,
        medication: medication,
        start_date: Date.current,
        end_date: Date.current - 1.day
      )

      expect(course).not_to be_valid
    end

    it "pieļauj neobligātu veterinārārsta apmeklējumu" do
      course = build(
        :medication_course,
        pet: pet,
        medication: medication,
        vet_visit: nil
      )

      expect(course).to be_valid
    end

    it "pieļauj vienādus sākuma un beigu datumus" do
      course = build(
        :medication_course,
        pet: pet,
        medication: medication,
        start_date: Date.current,
        end_date: Date.current
      )

      expect(course).to be_valid
    end
  end
end
