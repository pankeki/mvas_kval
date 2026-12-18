require "rails_helper"

RSpec.describe "Admin::SystemConfigurations", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin) { create(:user, role: "admin") }
  let(:user) { create(:user) }

  let!(:reminder_days) do
    create(:system_configuration,
           name: "vaccination_reminder_days",
           value: "7")
  end

  let!(:email_notifications) do
    create(:system_configuration,
           name: "email_notifications_enabled",
           value: "true")
  end

  let!(:internal_setting) do
    create(:system_configuration,
           name: "event_check_interval_minutes",
           value: "5")
  end

  describe "GET /admin/system_configurations" do
    it "allows an administrator to view system settings" do
      sign_in admin
      get admin_system_configurations_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sistēmas konfigurācija")
      expect(response.body).to include("Atgādinājuma ziņas sūtīšana")
      expect(response.body).to include("E-pasta paziņojumi")
    end

    it "does not display internal settings" do
      sign_in admin
      get admin_system_configurations_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("event_check_interval_minutes")
    end

    it "does not allow an unauthenticated visitor to view settings" do
      get admin_system_configurations_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not allow a regular user to view settings" do
      sign_in user
      get admin_system_configurations_path

      expect(response).to redirect_to(root_path)
    end
  end

  describe "PATCH /admin/system_configurations/:id" do
    it "allows an administrator to update a setting" do
      sign_in admin

      patch admin_system_configuration_path(reminder_days),
            params: { system_configuration: { value: "14" } }

      expect(response).to redirect_to(admin_system_configurations_path)
      expect(reminder_days.reload.value).to eq("14")
    end

    it "allows an administrator to disable email notifications" do
      sign_in admin

      patch admin_system_configuration_path(email_notifications),
            params: { system_configuration: { value: "false" } }

      expect(response).to redirect_to(admin_system_configurations_path)
      expect(email_notifications.reload.value).to eq("false")
    end

    it "does not allow a regular user to update a setting" do
      sign_in user

      patch admin_system_configuration_path(reminder_days),
            params: { system_configuration: { value: "30" } }

      expect(response).to redirect_to(root_path)
      expect(reminder_days.reload.value).to eq("7")
    end

    it "does not allow an unauthenticated visitor to update a setting" do
      patch admin_system_configuration_path(reminder_days),
            params: { system_configuration: { value: "30" } }

      expect(response).to redirect_to(new_user_session_path)
      expect(reminder_days.reload.value).to eq("7")
    end
  end
end