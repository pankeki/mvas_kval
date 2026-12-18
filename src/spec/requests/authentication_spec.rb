require "rails_helper"

RSpec.describe "Lietotāja autentifikācija", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user, email: "login_test@example.com", password: "Password123!") }

  describe "POST /users/sign_in" do
    it "veiksmīgi pieslēdz lietotāju ar pareiziem datiem" do
      user

      post user_session_path, params: {
        user: {
          email: "login_test@example.com",
          password: "Password123!"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(response).to redirect_to(root_path)

      get notifications_path
      expect(response).to have_http_status(:success)
    end

    it "neļauj pieslēgties ar nepareizu paroli" do
      user

      post user_session_path, params: {
        user: {
          email: "login_test@example.com",
          password: "WrongPassword123!"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pieslēgties ar nereģistrētu e-pasta adresi" do
      post user_session_path, params: {
        user: {
          email: "unknown@example.com",
          password: "Password123!"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pieslēgties, ja nav norādīta e-pasta adrese" do
      post user_session_path, params: {
        user: {
          email: "",
          password: "Password123!"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pieslēgties, ja nav norādīta parole" do
      user

      post user_session_path, params: {
        user: {
          email: "login_test@example.com",
          password: ""
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "saglabā lietotāja pieslēgšanos, ja atzīmēta opcija Atcerēties mani" do
      user

      post user_session_path, params: {
        user: {
          email: "login_test@example.com",
          password: "Password123!",
          remember_me: "1"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(response.cookies).to have_key("remember_user_token")
    end
  end

  describe "DELETE /users/sign_out" do
    it "ļauj autentificētam lietotājam izrakstīties" do
      sign_in user

      delete destroy_user_session_path

      expect(response).to redirect_to(root_path)
    end

    it "pēc izrakstīšanās liedz piekļuvi aizsargātai lapai" do
      sign_in user

      delete destroy_user_session_path
      get notifications_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "neļauj neautentificētam lietotājam izrakstīties" do
      delete destroy_user_session_path

      expect(response).to redirect_to(root_path)
    end

    it "izmanto DELETE metodi izrakstīšanās darbībai" do
      expect(
        Rails.application.routes.recognize_path(
          destroy_user_session_path,
          method: :delete
        )
      ).to include(controller: "devise/sessions", action: "destroy")
    end
  end
end