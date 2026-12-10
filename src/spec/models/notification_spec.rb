require 'rails_helper'

RSpec.describe Notification, type: :model do
  describe "validācijas" do
    it "ir derīgs ar lietotāju un ziņojumu" do
      notification = build(:notification, user: create(:user))

      expect(notification).to be_valid
    end

    it "nav derīgs bez ziņojuma" do
      notification = build(
        :notification,
        user: create(:user),
        message: nil
      )

      expect(notification).not_to be_valid
    end

    it "nepieciešams lietotājs" do
      notification = build(:notification, user: nil)

      expect(notification).not_to be_valid
    end
  end

  describe "noklusējuma vērtības" do
    it "jauns paziņojums pēc noklusējuma nav izlasīts" do
      notification = build(:notification, user: create(:user))

      expect(notification.read).to be(false)
    end
  end

  describe "neobligātās saistības" do
    it "pieļauj paziņojumu bez mājdzīvnieka un veselības ierakstiem" do
      notification = build(:notification, user: create(:user))

      expect(notification).to be_valid
    end
  end
end