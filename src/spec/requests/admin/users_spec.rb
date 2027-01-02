require "rails_helper"

RSpec.describe "Administratora lietotāju pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin) { create(:user, role: "admin") }
  let(:user) { create(:user) }

  describe "DELETE /admin/users/:id" do
    it "ļauj administratoram dzēst parasta lietotāja kontu" do
      sign_in admin
      user_id = user.id

      delete admin_user_path(user)

      expect(response).to redirect_to(admin_users_path)
      expect(User.exists?(user_id)).to be(false)
    end

    it "neļauj administratoram dzēst savu kontu" do
      sign_in admin
      admin_id = admin.id

      delete admin_user_path(admin)

      expect(response).to redirect_to(admin_users_path)
      expect(User.exists?(admin_id)).to be(true)
    end

    it "ļauj administratoram dzēst cita administratora kontu, ja sistēmā paliek cits administrators" do
      sign_in admin
      another_admin = create(:user, role: "admin")
      another_admin_id = another_admin.id

      delete admin_user_path(another_admin)

      expect(response).to redirect_to(admin_users_path)
      expect(User.exists?(another_admin_id)).to be(false)
    end

    it "neļauj parastam lietotājam dzēst cita lietotāja kontu" do
      sign_in user
      another_user = create(:user)
      another_user_id = another_user.id

      delete admin_user_path(another_user)

      expect(response).to redirect_to(root_path)
      expect(User.exists?(another_user_id)).to be(true)
    end

    it "neļauj neautentificētam lietotājam dzēst kontu" do
      another_user = create(:user)
      another_user_id = another_user.id

      delete admin_user_path(another_user)

      expect(response).to redirect_to(new_user_session_path)
      expect(User.exists?(another_user_id)).to be(true)
    end
  end

  describe "PATCH /admin/users/:id" do
    it "ļauj administratoram rediģēt cita lietotāja profila datus" do
      sign_in admin

      patch admin_user_path(user), params: {
        user: {
          first_name: "Jauns",
          last_name: "Vārds",
          email: "jauns@example.com"
        }
      }

      expect(response).to redirect_to(admin_user_path(user))
      expect(user.reload.first_name).to eq("Jauns")
      expect(user.last_name).to eq("Vārds")
      expect(user.email).to eq("jauns@example.com")
    end

    it "ļauj administratoram mainīt cita lietotāja lomu" do
      sign_in admin

      patch admin_user_path(user), params: {
        user: { role: "admin" }
      }

      expect(response).to redirect_to(admin_user_path(user))
      expect(user.reload.role).to eq("admin")
    end

    it "neļauj saglabāt profilu ar tukšu vārdu" do
      sign_in admin

      patch admin_user_path(user), params: {
        user: { first_name: "" }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.first_name).to eq("Testa")
    end

    it "neļauj administratoram noņemt sev administratora lomu" do
      sign_in admin

      patch admin_user_path(admin), params: {
        user: { role: "owner" }
      }

      expect(response).to redirect_to(edit_admin_user_path(admin))
      expect(admin.reload.role).to eq("admin")
    end

    it "neļauj noņemt pēdējā administratora lomu" do
      sign_in admin

      patch admin_user_path(admin), params: {
        user: { role: "owner" }
      }

      expect(response).to redirect_to(edit_admin_user_path(admin))
      expect(admin.reload.role).to eq("admin")
    end

    it "neļauj parastam lietotājam rediģēt cita lietotāja profilu" do
      sign_in user
      another_user = create(:user)
      original_name = another_user.first_name

      patch admin_user_path(another_user), params: {
        user: { first_name: "Mainīts" }
      }

      expect(response).to redirect_to(root_path)
      expect(another_user.reload.first_name).to eq(original_name)
    end

    it "neļauj neautentificētam lietotājam rediģēt profilu" do
      original_name = user.first_name

      patch admin_user_path(user), params: {
        user: { first_name: "Mainīts" }
      }

      expect(response).to redirect_to(new_user_session_path)
      expect(user.reload.first_name).to eq(original_name)
    end
  end


  describe "GET /admin/users/:id" do
    it "ļauj administratoram apskatīt cita lietotāja profilu" do
      sign_in admin

      get admin_user_path(user)

      expect(response).to have_http_status(:success)
      expect(response.body).to include(user.first_name)
      expect(response.body).to include(user.last_name)
      expect(response.body).to include(user.email)
      expect(response.body).to include("Mājdzīvnieka īpašnieks")
    end

    it "attēlo lietotāja reģistrācijas un atjaunināšanas datumus" do
      sign_in admin

      get admin_user_path(user)

      expect(response.body).to include(
                                 I18n.l(user.created_at.to_date, format: "%d.%m.%Y")
                               )
      expect(response.body).to include(
                                 I18n.l(user.updated_at.to_date, format: "%d.%m.%Y")
                               )
    end

    it "parāda saiti uz lietotāja profila rediģēšanu" do
      sign_in admin

      get admin_user_path(user)

      expect(response.body).to include(edit_admin_user_path(user))
      expect(response.body).to include("Rediģēt lietotāju")
    end

    it "neļauj parastam lietotājam apskatīt cita lietotāja profilu" do
      sign_in user
      another_user = create(:user)

      get admin_user_path(another_user)

      expect(response).to redirect_to(root_path)
    end

    it "neļauj neautentificētam lietotājam apskatīt profilu" do
      get admin_user_path(user)

      expect(response).to redirect_to(new_user_session_path)
    end
  end
end