require "rails_helper"

RSpec.describe "Administratora medikamentu katalogs", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin) { create(:user, role: "admin") }
  let(:user) { create(:user) }

  let(:valid_params) do
    {
      medication: {
        name: "Paracetamols",
        description: "Pretsāpju medikaments"
      }
    }
  end

  describe "Autorizācija" do
    it "neļauj neautentificētam lietotājam apskatīt katalogu" do
      get "/admin/medications"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "neļauj parastam lietotājam piekļūt katalogam" do
      sign_in user

      get "/admin/medications"

      expect(response).to redirect_to(root_path)
    end

    it "atļauj administratoram apskatīt katalogu" do
      sign_in admin

      get "/admin/medications"

      expect(response).to have_http_status(:success)
    end
  end

  describe "Medikamenta apskate" do
    before { sign_in admin }

    it "attēlo medikamentu sarakstu" do
      medication = create(:medication, name: "Ibuprofēns")

      get "/admin/medications"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(medication.name)
    end

    it "attēlo konkrēta medikamenta informāciju" do
      medication = create(:medication, name: "Amoksicilīns")

      get "/admin/medications/#{medication.id}"

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Amoksicilīns")
    end
  end

  describe "Medikamenta pievienošana" do
    before { sign_in admin }

    it "veiksmīgi pievieno jaunu medikamentu" do
      expect {
        post "/admin/medications", params: valid_params
      }.to change(Medication, :count).by(1)

      expect(response).to redirect_to(
                            admin_medication_path(Medication.last)
                          )
      expect(Medication.last.name).to eq("Paracetamols")
    end

    it "nepievieno medikamentu bez nosaukuma" do
      params = valid_params.deep_dup
      params[:medication][:name] = ""

      expect {
        post "/admin/medications", params: params
      }.not_to change(Medication, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "nepievieno medikamentu ar jau esošu nosaukumu" do
      create(:medication, name: "Ibuprofēns")
      params = valid_params.deep_dup
      params[:medication][:name] = "Ibuprofēns"

      expect {
        post "/admin/medications", params: params
      }.not_to change(Medication, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Medikamenta rediģēšana" do
    before { sign_in admin }

    let!(:medication) do
      create(:medication, name: "Sākotnējais medikaments")
    end

    it "veiksmīgi rediģē medikamenta informāciju" do
      patch "/admin/medications/#{medication.id}", params: {
        medication: {
          name: "Atjaunots medikaments",
          description: "Atjaunots apraksts"
        }
      }

      expect(response).to redirect_to(
                            admin_medication_path(medication)
                          )
      expect(medication.reload.name).to eq("Atjaunots medikaments")
      expect(medication.description).to eq("Atjaunots apraksts")
    end

    it "neļauj saglabāt medikamentu bez nosaukuma" do
      patch "/admin/medications/#{medication.id}", params: {
        medication: {
          name: "",
          description: "Apraksts"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(medication.reload.name).to eq("Sākotnējais medikaments")
    end
  end

  describe "Medikamenta dzēšana" do
    before { sign_in admin }

    it "veiksmīgi dzēš neizmantotu medikamentu" do
      medication = create(:medication, name: "Dzēšamais medikaments")

      expect {
        delete "/admin/medications/#{medication.id}"
      }.to change(Medication, :count).by(-1)

      expect(response).to redirect_to(admin_medications_path)
    end

    it "neļauj dzēst medikamentu, kas tiek izmantots kursā" do
      medication = create(:medication, name: "Izmantotais medikaments")
      create(:medication_course, medication: medication)

      expect {
        delete "/admin/medications/#{medication.id}"
      }.not_to change(Medication, :count)

      expect(response).to redirect_to(
                            admin_medication_path(medication)
                          )
      expect(flash[:alert]).to be_present
    end
  end
end