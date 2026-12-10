require 'rails_helper'

RSpec.describe SystemConfiguration, type: :model do
  describe "validācijas" do
    it "ir derīga ar korektiem datiem" do
      configuration = build(
        :system_configuration,
        name: "test_setting",
        value: "10"
      )

      expect(configuration).to be_valid
    end

    it "nepieciešams konfigurācijas nosaukums" do
      configuration = build(:system_configuration, name: nil)

      expect(configuration).not_to be_valid
    end

    it "nepieņem atkārtotu konfigurācijas nosaukumu" do
      create(
        :system_configuration,
        name: "test_setting",
        value: "10"
      )

      configuration = build(
        :system_configuration,
        name: "test_setting",
        value: "20"
      )

      expect(configuration).not_to be_valid
    end
  end

  describe "vakcinācijas atgādinājuma dienas" do
    it "pieņem nulli" do
      configuration = build(
        :system_configuration,
        name: "vaccination_reminder_days",
        value: "0"
      )

      expect(configuration).to be_valid
    end

    it "nepieņem negatīvu skaitli" do
      configuration = build(
        :system_configuration,
        name: "vaccination_reminder_days",
        value: "-1"
      )

      expect(configuration).not_to be_valid
    end

    it "nepieņem tekstu skaitļa vietā" do
      configuration = build(
        :system_configuration,
        name: "vaccination_reminder_days",
        value: "abc"
      )

      expect(configuration).not_to be_valid
    end
  end

  describe "notikumu pārbaudes intervāls" do
    it "pieņem intervālu no 1 līdz 60" do
      configuration = build(
        :system_configuration,
        name: "event_check_interval_minutes",
        value: "60"
      )

      expect(configuration).to be_valid
    end

    it "nepieņem intervālu, kas mazāks par 1" do
      configuration = build(
        :system_configuration,
        name: "event_check_interval_minutes",
        value: "0"
      )

      expect(configuration).not_to be_valid
    end

    it "nepieņem intervālu, kas lielāks par 60" do
      configuration = build(
        :system_configuration,
        name: "event_check_interval_minutes",
        value: "61"
      )

      expect(configuration).not_to be_valid
    end
  end

  describe "e-pasta paziņojumu iestatījums" do
    it "pieņem true un false" do
      %w[true false].each do |value|
        configuration = build(
          :system_configuration,
          name: "email_notifications_enabled",
          value: value
        )

        expect(configuration).to be_valid
      end
    end

    it "nepieņem citas vērtības" do
      configuration = build(
        :system_configuration,
        name: "email_notifications_enabled",
        value: "yes"
      )

      expect(configuration).not_to be_valid
    end
  end
end