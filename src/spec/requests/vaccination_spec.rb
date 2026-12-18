require "rails_helper"

RSpec.describe "Vakcināciju pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:other_pet) { create(:pet, user: other_user) }
  let(:vaccine) { create(:vaccine) }
  let(:vet_visit) { create(:vet_visit, pet: pet) }

  let(:valid_params) do
    {
      vaccination: {
        pet_id: pet.id,
        vaccine_id: vaccine.id,
        vet_visit_id: vet_visit.id,
        vaccination_date: Date.current,
        next_vaccination_date: Date.current + 1.year,
        notes: "Testa piezīmes"
      }
    }
  end

  describe "Autorizācija" do
    it "neļauj neautentificētam lietotājam apskatīt vakcinācijas" do
      get "/vaccinations"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "atļauj lietotājam apskatīt savas vakcinācijas" do
      sign_in user
      vaccination = create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      get "/vaccinations"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(vaccine.name)
    end

    it "nerāda cita lietotāja vakcinācijas" do
      sign_in user
      other_vaccine = create(:vaccine, name: "Cita vakcīna")
      other_visit = create(:vet_visit, pet: other_pet)

      create(
        :vaccination,
        pet: other_pet,
        vaccine: other_vaccine,
        vet_visit: other_visit
      )

      get "/vaccinations"

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Cita vakcīna")
    end

    it "neļauj apskatīt cita lietotāja vakcinācijas rediģēšanas formu" do
      sign_in user
      other_visit = create(:vet_visit, pet: other_pet)
      vaccination = create(
        :vaccination,
        pet: other_pet,
        vaccine: vaccine,
        vet_visit: other_visit
      )

      get "/vaccinations/#{vaccination.id}/edit"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "Vakcinācijas pievienošana" do
    before { sign_in user }

    it "veiksmīgi pievieno vakcināciju" do
      expect {
        post "/vaccinations", params: valid_params
      }.to change(Vaccination, :count).by(1)

      expect(response).to redirect_to(vaccinations_path)
      expect(Vaccination.last.pet).to eq(pet)
    end

    it "nepievieno vakcināciju bez obligātajiem datiem" do
      params = valid_params.deep_dup
      params[:vaccination][:vaccination_date] = nil

      expect {
        post "/vaccinations", params: params
      }.not_to change(Vaccination, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pievienot vakcināciju cita lietotāja mājdzīvniekam" do
      params = valid_params.deep_dup
      params[:vaccination][:pet_id] = other_pet.id

      expect {
        post "/vaccinations", params: params
      }.not_to change(Vaccination, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj izmantot cita lietotāja veterinārārsta apmeklējumu" do
      other_visit = create(:vet_visit, pet: other_pet)
      params = valid_params.deep_dup
      params[:vaccination][:vet_visit_id] = other_visit.id

      expect {
        post "/vaccinations", params: params
      }.not_to change(Vaccination, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj piesaistīt cita mājdzīvnieka veterinārārsta apmeklējumu" do
      another_pet = create(:pet, user: user)
      another_visit = create(:vet_visit, pet: another_pet)
      params = valid_params.deep_dup
      params[:vaccination][:vet_visit_id] = another_visit.id

      expect {
        post "/vaccinations", params: params
      }.not_to change(Vaccination, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Vakcinācijas rediģēšana" do
    before { sign_in user }

    let!(:vaccination) do
      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )
    end

    it "atļauj rediģēt savu vakcināciju" do
      new_date = Date.current + 2.years

      patch "/vaccinations/#{vaccination.id}", params: {
        vaccination: {
          pet_id: pet.id,
          vaccine_id: vaccine.id,
          vet_visit_id: vet_visit.id,
          vaccination_date: Date.current,
          next_vaccination_date: new_date,
          notes: "Atjaunotas piezīmes"
        }
      }

      expect(response).to redirect_to(vaccinations_path)
      expect(vaccination.reload.next_vaccination_date).to eq(new_date)
      expect(vaccination.notes).to eq("Atjaunotas piezīmes")
    end

    it "neļauj rediģēt cita lietotāja vakcināciju" do
      other_visit = create(:vet_visit, pet: other_pet)
      other_vaccination = create(
        :vaccination,
        pet: other_pet,
        vaccine: create(:vaccine, name: "Cita lietotāja vakcīna"),
        vet_visit: other_visit
      )

      patch "/vaccinations/#{other_vaccination.id}", params: {
        vaccination: {
          notes: "Mainītas piezīmes"
        }
      }

      expect(response).to have_http_status(:not_found)
      expect(other_vaccination.reload.notes).not_to eq("Mainītas piezīmes")
    end

    it "noraida vakcināciju ar nederīgu datumu secību" do
      patch "/vaccinations/#{vaccination.id}", params: {
        vaccination: {
          pet_id: pet.id,
          vaccine_id: vaccine.id,
          vet_visit_id: vet_visit.id,
          vaccination_date: Date.current,
          next_vaccination_date: Date.current - 1.day
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(vaccination.reload.next_vaccination_date).to eq(Date.current + 1.year)
    end
  end

  describe "Vakcinācijas dzēšana" do
    before { sign_in user }

    it "atļauj dzēst savu vakcināciju" do
      vaccination = create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      expect {
        delete "/vaccinations/#{vaccination.id}"
      }.to change(Vaccination, :count).by(-1)

      expect(response).to redirect_to(vaccinations_path)
    end

    it "neļauj dzēst cita lietotāja vakcināciju" do
      other_visit = create(:vet_visit, pet: other_pet)
      vaccination = create(
        :vaccination,
        pet: other_pet,
        vaccine: create(:vaccine),
        vet_visit: other_visit
      )

      expect {
        delete "/vaccinations/#{vaccination.id}"
      }.not_to change(Vaccination, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end