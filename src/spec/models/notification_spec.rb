require 'rails_helper'

RSpec.describe Notification, type: :model do
  let(:user) { create(:user) }

  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      expect(build(:notification, user: user)).to be_valid
    end

    it "nepieciešams lietotājs" do
      expect(build(:notification, user: nil)).not_to be_valid
    end

    it "nepieciešams ziņojums" do
      expect(build(:notification, user: user, message: nil)).not_to be_valid
    end

    it "nepieņem ziņojumu, kas garāks par 100 rakstzīmēm" do
      expect(build(:notification, user: user, message: "A" * 101)).not_to be_valid
    end

    it "nepieciešams virsraksts" do
      expect(build(:notification, user: user, title: nil)).not_to be_valid
    end

    it "nepieņem virsrakstu, kas garāks par 150 rakstzīmēm" do
      expect(build(:notification, user: user, title: "A" * 151)).not_to be_valid
    end

    it "nepieciešams paziņojuma veids" do
      expect(build(:notification, user: user, type: nil)).not_to be_valid
    end

    it "nepieņem paziņojuma veidu, kas garāks par 50 rakstzīmēm" do
      expect(build(:notification, user: user, type: "A" * 51)).not_to be_valid
    end

    it "nepieciešams statuss" do
      expect(build(:notification, user: user, status: nil)).not_to be_valid
    end

    it "nepieņem statusu, kas garāks par 20 rakstzīmēm" do
      expect(build(:notification, user: user, status: "A" * 21)).not_to be_valid
    end

    it "pieņem neizlasīta paziņojuma vērtību" do
      expect(build(:notification, user: user, read: false)).to be_valid
    end

    it "pieņem izlasīta paziņojuma vērtību" do
      expect(build(:notification, user: user, read: true)).to be_valid
    end
  end

  describe "noklusējuma vērtības" do
    it "jauns paziņojums pēc noklusējuma nav izlasīts" do
      expect(build(:notification, user: user).read).to be(false)
    end
  end

  describe "neobligātās saistības" do
    it "pieļauj paziņojumu bez mājdzīvnieka" do
      expect(build(:notification, user: user, pet: nil)).to be_valid
    end

    it "pieļauj paziņojumu bez vakcinācijas" do
      expect(build(:notification, user: user, vaccination: nil)).to be_valid
    end

    it "pieļauj paziņojumu bez veterinārārsta apmeklējuma" do
      expect(build(:notification, user: user, vet_visit: nil)).to be_valid
    end

    it "pieļauj paziņojumu bez medikamentu kursa" do
      expect(build(:notification, user: user, medication_course: nil)).to be_valid
    end
  end
end