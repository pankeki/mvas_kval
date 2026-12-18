require "rails_helper"

RSpec.describe "Autorizācija", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:admin) { create(:user, role: "admin") }

  let(:browser_headers) do
    {
      "HTTP_USER_AGENT" => "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
      "Accept" => "text/html"
    }
  end

  describe "Paziņojumi" do
    it "neļauj neautentificētam lietotājam apskatīt paziņojumus" do
      get "/notifications"
      expect(response).to redirect_to(new_user_session_path)
    end

    it "atļauj autentificētam lietotājam apskatīt paziņojumus" do
      sign_in user
      get "/notifications"
      expect(response).to have_http_status(:success)
    end
  end

  describe "Administratora sadaļas" do
    let(:admin_paths) do
      [
        "/admin",
        "/admin/users",
        "/admin/pets",
        "/admin/system_configurations",
        "/admin/vaccinations",
        "/admin/vet_visits",
        "/admin/vet_visits/health_history",
        "/admin/medication_courses",
        "/admin/notifications",
        "/admin/vaccines",
        "/admin/medications"
      ]
    end

    it "neļauj neautentificētam lietotājam piekļūt administratora sadaļām" do
      admin_paths.each do |path|
        get path, headers: browser_headers
        expect(response).to redirect_to(new_user_session_path), "Neizdevās pārbaudīt #{path}"
      end
    end

    it "neļauj parastam lietotājam piekļūt administratora sadaļām" do
      sign_in user

      admin_paths.each do |path|
        get path, headers: browser_headers
        expect(response).to redirect_to(root_path), "Neizdevās pārbaudīt #{path}"
      end
    end

    it "atļauj administratoram piekļūt administratora sadaļām" do
      sign_in admin

      admin_paths.each do |path|
        get path, headers: browser_headers
        expect(response).to have_http_status(:success), "Neizdevās pārbaudīt #{path}"
      end
    end
  end
end