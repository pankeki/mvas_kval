require "rails_helper"

RSpec.describe "Lietotāja profila rediģēšana", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) do
    create(
      :user,
      email: "profile_test@example.com",
      password: "Password123!"
    )
  end

  describe "GET /users/edit" do
    it "attēlo profila rediģēšanas formu" do
      sign_in user

      get edit_user_registration_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Mana profila iestatījumi")
      expect(response.body).to include("Vārds")
      expect(response.body).to include("Uzvārds")
      expect(response.body).to include("E-pasta adrese")
      expect(response.body).to include("Pašreizējā parole")
    end

    it "attēlo pašreizējā lietotāja profila datus" do
      sign_in user

      get edit_user_registration_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include("profile_test@example.com")
      expect(response.body).to include("Testa")
      expect(response.body).to include("Lietotājs")
    end

    it "neļauj neautentificētam lietotājam apskatīt profilu" do
      get edit_user_registration_path

      expect(response).to redirect_to(new_user_session_path)
    end

  end

  describe "PUT /users" do
    it "veiksmīgi atjaunina profila informāciju" do
      sign_in user

      put user_registration_path, params: {
        user: {
          first_name: "Jaunais",
          last_name: "Lietotājs",
          email: "new_profile@example.com",
          current_password: "Password123!"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(user.reload.first_name).to eq("Jaunais")
      expect(user.reload.last_name).to eq("Lietotājs")
      expect(user.reload.email).to eq("new_profile@example.com")
    end

    it "saglabā esošo paroli, ja jaunās paroles lauki ir tukši" do
      sign_in user

      put user_registration_path, params: {
        user: {
          first_name: user.first_name,
          last_name: user.last_name,
          email: user.email,
          password: "",
          password_confirmation: "",
          current_password: "Password123!"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(user.reload.valid_password?("Password123!")).to be(true)
    end

    it "veiksmīgi nomaina paroli" do
      sign_in user

      put user_registration_path, params: {
        user: {
          first_name: user.first_name,
          last_name: user.last_name,
          email: user.email,
          password: "NewPassword123!",
          password_confirmation: "NewPassword123!",
          current_password: "Password123!"
        }
      }

      expect(response).to have_http_status(:redirect)
      expect(user.reload.valid_password?("NewPassword123!")).to be(true)
    end

    it "noraida izmaiņas, ja norādīta nepareiza pašreizējā parole" do
      sign_in user

      put user_registration_path, params: {
        user: {
          first_name: "Nomainīts",
          current_password: "WrongPassword123!"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.first_name).not_to eq("Nomainīts")
    end

    it "noraida izmaiņas, ja nav norādīta pašreizējā parole" do
      sign_in user

      put user_registration_path, params: {
        user: {
          first_name: "Nomainīts",
          current_password: ""
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.first_name).not_to eq("Nomainīts")
    end

    it "noraida jau reģistrētu e-pasta adresi" do
      create(:user, email: "taken@example.com")
      sign_in user

      put user_registration_path, params: {
        user: {
          email: "taken@example.com",
          current_password: "Password123!"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.email).to eq("profile_test@example.com")
    end
  end


  describe "DELETE /users" do
    it "veiksmīgi dzēš lietotāja kontu" do
      sign_in user
      user_id = user.id

      delete user_registration_path, params: {
        user: { current_password: "Password123!" }
      }

      expect(response).to have_http_status(:redirect)
      expect(User.exists?(user_id)).to be(false)
    end

    it "dzēš lietotāja mājdzīvniekus un paziņojumus kopā ar kontu" do
      pet = create(:pet, user: user)
      notification = create(:notification, user: user)
      user_id = user.id

      sign_in user

      delete user_registration_path, params: {
        user: { current_password: "Password123!" }
      }

      expect(response).to have_http_status(:redirect)
      expect(User.exists?(user_id)).to be(false)
      expect(Pet.exists?(pet.id)).to be(false)
      expect(Notification.exists?(notification.id)).to be(false)
    end

    it "atļauj dzēst kontu bez pašreizējās paroles ievadīšanas" do
      sign_in user
      user_id = user.id

      delete user_registration_path

      expect(response).to have_http_status(:redirect)
      expect(User.exists?(user_id)).to be(false)
    end

    it "neļauj neautentificētam lietotājam dzēst kontu" do
      delete user_registration_path

      expect(response).to redirect_to(new_user_session_path)
    end
  end
end