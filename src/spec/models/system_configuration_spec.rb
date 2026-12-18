require 'rails_helper'

RSpec.describe SystemConfiguration, type: :model do
  describe "validācijas" do
    it "ir derīga ar korektiem datiem" do
      expect(build(:system_configuration, name: "test_setting", value: "10")).to be_valid
    end

    it "nepieciešams konfigurācijas nosaukums" do
      expect(build(:system_configuration, name: nil)).not_to be_valid
    end

    it "nepieņem tukšu konfigurācijas nosaukumu" do
      expect(build(:system_configuration, name: "")).not_to be_valid
    end

    it "nepieņem atkārtotu konfigurācijas nosaukumu" do
      create(:system_configuration, name: "test_setting", value: "10")

      expect(build(:system_configuration, name: "test_setting", value: "20")).not_to be_valid
    end

    it "nepieņem nosaukumu, kas garāks par 150 rakstzīmēm" do
      expect(build(:system_configuration, name: "a" * 151)).not_to be_valid
    end

    it "pieļauj tukšu aprakstu" do
      expect(build(:system_configuration, description: "")).to be_valid
    end

    it "nepieņem aprakstu, kas garāks par 100 rakstzīmēm" do
      expect(build(:system_configuration, description: "a" * 101)).not_to be_valid
    end
  end

  describe "vakcinācijas atgādinājuma dienas" do
    it "pieņem minimālo vērtību 0" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "0")).to be_valid
    end

    it "pieņem maksimālo vērtību 365" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "365")).to be_valid
    end

    it "nepieņem negatīvu skaitli" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "-1")).not_to be_valid
    end

    it "nepieņem vērtību, kas lielāka par 365" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "366")).not_to be_valid
    end

    it "nepieņem tekstu skaitļa vietā" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "abc")).not_to be_valid
    end

    it "nepieņem decimālskaitli" do
      expect(build(:system_configuration, name: "vaccination_reminder_days", value: "1.5")).not_to be_valid
    end
  end

  describe "notikumu pārbaudes intervāls" do
    it "pieņem minimālo vērtību 1" do
      expect(build(:system_configuration, name: "event_check_interval_minutes", value: "1")).to be_valid
    end

    it "pieņem maksimālo vērtību 60" do
      expect(build(:system_configuration, name: "event_check_interval_minutes", value: "60")).to be_valid
    end

    it "nepieņem vērtību, kas mazāka par 1" do
      expect(build(:system_configuration, name: "event_check_interval_minutes", value: "0")).not_to be_valid
    end

    it "nepieņem vērtību, kas lielāka par 60" do
      expect(build(:system_configuration, name: "event_check_interval_minutes", value: "61")).not_to be_valid
    end

    it "nepieņem tekstu skaitļa vietā" do
      expect(build(:system_configuration, name: "event_check_interval_minutes", value: "abc")).not_to be_valid
    end
  end

  describe "e-pasta paziņojumu iestatījums" do
    it "pieņem true" do
      expect(build(:system_configuration, name: "email_notifications_enabled", value: "true")).to be_valid
    end

    it "pieņem false" do
      expect(build(:system_configuration, name: "email_notifications_enabled", value: "false")).to be_valid
    end

    it "nepieņem citas vērtības" do
      expect(build(:system_configuration, name: "email_notifications_enabled", value: "yes")).not_to be_valid
    end

    it "nepieņem tukšu vērtību" do
      expect(build(:system_configuration, name: "email_notifications_enabled", value: "")).not_to be_valid
    end
  end
end