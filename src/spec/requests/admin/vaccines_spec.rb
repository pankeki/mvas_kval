require "rails_helper"

RSpec.describe "Administratora vakcīnu katalogs", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin) { create(:user, role: "admin") }
  let(:user) { create(:user, role: "owner") }
  let(:vaccine) { create(:vaccine) }

  describe "Vakcīnu kataloga apskate (VU-9)" do
    it "atļauj administratoram apskatīt vakcīnu katalogu" do
      sign_in admin
      vaccine

      get "/admin/vaccines"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(vaccine.name)
    end

    it "neļauj parastam lietotājam apskatīt katalogu" do
      sign_in user

      get "/admin/vaccines"

      expect(response).to redirect_to(root_path)
    end

    it "neļauj neautentificētam apmeklētājam apskatīt katalogu" do
      get "/admin/vaccines"

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "Vakcīnas pievienošana (VU-5)" do
    before { sign_in admin }

    it "atļauj pievienot jaunu vakcīnu" do
      expect {
        post "/admin/vaccines", params: {
          vaccine: {
            name: "Jauna testa vakcīna",
            description: "Jaunās vakcīnas apraksts"
          }
        }
      }.to change(Vaccine, :count).by(1)

      expect(response).to redirect_to("/admin/vaccines")
      expect(Vaccine.last.name).to eq("Jauna testa vakcīna")
    end

    it "noraida vakcīnu bez nosaukuma" do
      expect {
        post "/admin/vaccines", params: {
          vaccine: { name: "", description: "Apraksts" }
        }
      }.not_to change(Vaccine, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "noraida vakcīnu ar jau esošu nosaukumu" do
      existing = create(:vaccine)

      expect {
        post "/admin/vaccines", params: {
          vaccine: { name: existing.name, description: "Cits apraksts" }
        }
      }.not_to change(Vaccine, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Vakcīnas rediģēšana (VU-7)" do
    before { sign_in admin }

    it "atļauj apskatīt vakcīnas rediģēšanas formu" do
      get "/admin/vaccines/#{vaccine.id}/edit"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(vaccine.name)
    end

    it "atļauj rediģēt vakcīnas informāciju" do
      patch "/admin/vaccines/#{vaccine.id}", params: {
        vaccine: {
          name: "Rediģēta vakcīna",
          description: "Atjaunots apraksts"
        }
      }

      expect(response).to redirect_to("/admin/vaccines/#{vaccine.id}")
      expect(vaccine.reload.name).to eq("Rediģēta vakcīna")
      expect(vaccine.description).to eq("Atjaunots apraksts")
    end

    it "noraida vakcīnas nosaukuma iztukšošanu" do
      patch "/admin/vaccines/#{vaccine.id}", params: {
        vaccine: { name: "", description: "Apraksts" }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(vaccine.reload.name).to eq("Testa vakcīna")
    end
  end

  describe "Vakcīnas dzēšana (VU-8)" do
    before { sign_in admin }

    it "atļauj dzēst vakcīnu, kas netiek izmantota" do
      unused_vaccine = create(:vaccine)

      expect {
        delete "/admin/vaccines/#{unused_vaccine.id}"
      }.to change(Vaccine, :count).by(-1)

      expect(response).to redirect_to("/admin/vaccines")
    end

    it "neļauj dzēst vakcīnu, kas tiek izmantota vakcinācijās" do
      used_vaccine = create(:vaccine)
      pet = create(:pet, user: admin)
      visit = create(:vet_visit, pet: pet)
      create(:vaccination, pet: pet, vaccine: used_vaccine, vet_visit: visit)

      expect {
        delete "/admin/vaccines/#{used_vaccine.id}"
      }.not_to change(Vaccine, :count)

      expect(response).to redirect_to("/admin/vaccines")
      expect(Vaccine.exists?(used_vaccine.id)).to be(true)
    end
  end
end