require "rails_helper"

RSpec.describe "Veterinārārsta apmeklējumu pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:other_pet) { create(:pet, user: other_user) }

  let(:valid_params) do
    {
      vet_visit: {
        pet_id: pet.id,
        visit_date: Date.current,
        status: "Plānots",
        veterinarian: "Jauns veterinārārsts",
        clinic: "Jauna klīnika",
        diagnosis: "Testa diagnoze",
        treatment: "Testa ārstēšana",
        notes: "Testa piezīmes"
      }
    }
  end

  describe "Autorizācija" do
    it "neļauj neautentificētam lietotājam apskatīt apmeklējumus" do
      get "/vet_visits"
      expect(response).to redirect_to(new_user_session_path)
    end

    it "atļauj lietotājam apskatīt savus apmeklējumus" do
      sign_in user
      visit = create(:vet_visit, pet: pet)

      get "/vet_visits"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(visit.veterinarian)
    end

    it "nerāda cita lietotāja apmeklējumus" do
      sign_in user
      create(
        :vet_visit,
        pet: other_pet,
        veterinarian: "Cita lietotāja veterinārārsts"
      )

      get "/vet_visits"

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Cita lietotāja veterinārārsts")
    end
  end

  describe "Apmeklējuma pievienošana" do
    before { sign_in user }

    it "veiksmīgi pievieno apmeklējumu" do
      expect {
        post "/vet_visits", params: valid_params
      }.to change(VetVisit, :count).by(1)

      expect(response).to redirect_to(vet_visits_path)
      expect(VetVisit.last.pet).to eq(pet)
    end

    it "nepievieno apmeklējumu bez obligātā datuma" do
      params = valid_params.deep_dup
      params[:vet_visit][:visit_date] = nil

      expect {
        post "/vet_visits", params: params
      }.not_to change(VetVisit, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pievienot apmeklējumu cita lietotāja mājdzīvniekam" do
      params = valid_params.deep_dup
      params[:vet_visit][:pet_id] = other_pet.id

      expect {
        post "/vet_visits", params: params
      }.not_to change(VetVisit, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Apmeklējuma rediģēšana" do
    before { sign_in user }

    let!(:vet_visit) { create(:vet_visit, pet: pet) }

    it "atļauj rediģēt savu apmeklējumu" do
      patch "/vet_visits/#{vet_visit.id}", params: {
        vet_visit: {
          veterinarian: "Atjaunots veterinārārsts",
          notes: "Atjaunotas piezīmes"
        }
      }

      expect(response).to redirect_to(vet_visits_path)
      expect(vet_visit.reload.veterinarian).to eq("Atjaunots veterinārārsts")
      expect(vet_visit.notes).to eq("Atjaunotas piezīmes")
    end

    it "neļauj rediģēt cita lietotāja apmeklējumu" do
      other_visit = create(:vet_visit, pet: other_pet)

      patch "/vet_visits/#{other_visit.id}", params: {
        vet_visit: {
          notes: "Nesankcionētas izmaiņas"
        }
      }

      expect(response).to have_http_status(:not_found)
      expect(other_visit.reload.notes).not_to eq("Nesankcionētas izmaiņas")
    end

    it "noraida apmeklējumu ar nederīgu datumu" do
      patch "/vet_visits/#{vet_visit.id}", params: {
        vet_visit: {
          visit_date: nil
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(vet_visit.reload.visit_date).to eq(Date.current)
    end
  end

  describe "Apmeklējuma dzēšana" do
    before { sign_in user }

    it "atļauj dzēst savu apmeklējumu" do
      visit = create(:vet_visit, pet: pet)

      expect {
        delete "/vet_visits/#{visit.id}"
      }.to change(VetVisit, :count).by(-1)

      expect(response).to redirect_to(vet_visits_path)
    end

    it "neļauj dzēst cita lietotāja apmeklējumu" do
      visit = create(:vet_visit, pet: other_pet)

      expect {
        delete "/vet_visits/#{visit.id}"
      }.not_to change(VetVisit, :count)

      expect(response).to have_http_status(:not_found)
    end
  end


  describe "Veterinārārsta apmeklējumu apskate (VA-5)" do
    before { sign_in user }

    it "attēlo apmeklējuma informāciju sarakstā" do
      visit = create(
        :vet_visit,
        pet: pet,
        veterinarian: "Pārbaudes veterinārārsts",
        clinic: "Pārbaudes klīnika",
        diagnosis: "Pārbaudes diagnoze"
      )

      get "/vet_visits"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(pet.name)
      expect(response.body).to include("Pārbaudes veterinārārsts")
      expect(response.body).to include("Pārbaudes klīnika")
      expect(response.body).to include("Pārbaudes diagnoze")
    end
  end

  describe "Mājdzīvnieka veselības vēsture (VA-4)" do
    before { sign_in user }

    it "attēlo vakcinācijas, apmeklējumus un medikamentu kursus" do
      vaccine = create(:vaccine, name: "Vēstures testa vakcīna")
      visit = create(
        :vet_visit,
        pet: pet,
        veterinarian: "Vēstures veterinārārsts",
        diagnosis: "Vēstures diagnoze"
      )

      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: visit
      )

      medication = create(:medication, name: "Vēstures testa medikaments")
      create(
        :medication_course,
        pet: pet,
        medication: medication
      )

      get "/vet_visits/pets/#{pet.id}/health_history"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(pet.name)
      expect(response.body).to include("Vēstures testa vakcīna")
      expect(response.body).to include("Vēstures veterinārārsts")
      expect(response.body).to include("Vēstures testa medikaments")
    end

    it "attēlo paziņojumu, ja veselības vēsture ir tukša" do
      get "/vet_visits/pets/#{pet.id}/health_history"

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Veselības vēsture vēl ir tukša")
    end

    it "neļauj apskatīt cita lietotāja mājdzīvnieka veselības vēsturi" do
      get "/vet_visits/pets/#{other_pet.id}/health_history"

      expect(response).to have_http_status(:not_found)
    end
  end
end