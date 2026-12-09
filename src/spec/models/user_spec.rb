require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validācijas" do
    it "ir derīgs ar korektiem datiem" do
      user = build(:user)

      expect(user).to be_valid
    end

    it "nepieciešams vārds" do
      user = build(:user, first_name: nil)

      expect(user).not_to be_valid
    end

    it "nepieciešams uzvārds" do
      user = build(:user, last_name: nil)

      expect(user).not_to be_valid
    end

    it "pieņem tikai atļautās lietotāja lomas" do
      %w[owner admin].each do |role|
        user = build(:user, role: role)

        expect(user).to be_valid
      end
    end

    it "nepieņem neatļautu lietotāja lomu" do
      user = build(:user, role: "guest")

      expect(user).not_to be_valid
    end

    it "nepieņem atkārtotu e-pasta adresi" do
      existing_user = create(:user)

      user = build(:user, email: existing_user.email)

      expect(user).not_to be_valid
    end
  end

  describe "admin? metode" do
    it "atgriež true administratoram" do
      user = build(:user, role: "admin")

      expect(user.admin?).to be(true)
    end

    it "atgriež false parastam lietotājam" do
      user = build(:user, role: "owner")

      expect(user.admin?).to be(false)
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