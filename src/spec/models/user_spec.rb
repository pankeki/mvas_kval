require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      expect(build(:user)).to be_valid
    end

    it "nepieciešams vārds" do
      expect(build(:user, first_name: nil)).not_to be_valid
    end

    it "nepieciešams uzvārds" do
      expect(build(:user, last_name: nil)).not_to be_valid
    end

    it "nepieņem pārāk garu vārdu" do
      expect(build(:user, first_name: "A" * 101)).not_to be_valid
    end

    it "nepieņem pārāk garu uzvārdu" do
      expect(build(:user, last_name: "A" * 101)).not_to be_valid
    end

    it "pieņem tikai atļautās lietotāja lomas" do
      %w[owner admin].each do |role|
        expect(build(:user, role: role)).to be_valid
      end
    end

    it "nepieņem neatļautu lietotāja lomu" do
      expect(build(:user, role: "guest")).not_to be_valid
    end

    it "automātiski piešķir īpašnieka lomu, ja tā nav norādīta" do
      user = build(:user, role: nil)

      user.valid?

      expect(user.role).to eq("owner")
    end

    it "nepieņem atkārtotu e-pasta adresi" do
      existing_user = create(:user)

      expect(build(:user, email: existing_user.email)).not_to be_valid
    end

    it "nepieņem pārāk garu e-pasta adresi" do
      expect(build(:user, email: "#{'a' * 245}@example.com")).not_to be_valid
    end
  end

  describe "paroles validācija" do
    it "pieņem paroli ar lielo un mazo burtu, ciparu un speciālo rakstzīmi" do
      expect(build(:user, password: "Password123!")).to be_valid
    end

    it "nepieņem paroli bez lielā burta" do
      expect(build(:user, password: "password123!")).not_to be_valid
    end

    it "nepieņem paroli bez mazā burta" do
      expect(build(:user, password: "PASSWORD123!")).not_to be_valid
    end

    it "nepieņem paroli bez cipara" do
      expect(build(:user, password: "Password!!!!")).not_to be_valid
    end

    it "nepieņem paroli bez speciālās rakstzīmes" do
      expect(build(:user, password: "Password123")).not_to be_valid
    end
  end

  describe "admin? metode" do
    it "atgriež true administratoram" do
      expect(build(:user, role: "admin").admin?).to be(true)
    end

    it "atgriež false parastam lietotājam" do
      expect(build(:user, role: "owner").admin?).to be(false)
    end
  end

  describe "saistības" do
    it "dzēš lietotāja mājdzīvniekus, dzēšot lietotāju" do
      user = create(:user)
      pet = create(:pet, user: user)

      user.destroy!

      expect(Pet.exists?(pet.id)).to be(false)
    end

    it "dzēš lietotāja paziņojumus, dzēšot lietotāju" do
      user = create(:user)
      notification = create(:notification, user: user)

      user.destroy!

      expect(Notification.exists?(notification.id)).to be(false)
    end
  end
end