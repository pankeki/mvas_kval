require "rails_helper"

RSpec.describe "Medikamentu lietošanas kursu pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:pet) { create(:pet, user: user) }
  let(:other_pet) { create(:pet, user: other_user) }
  let(:medication) { create(:medication) }

  let(:valid_params) do
    {
      medication_course: {
        pet_id: pet.id,
        medication_id: medication.id,
        dose: "2 tabletes",
        frequency: "2 reizes dienā",
        start_date: Date.current,
        end_date: Date.current + 10.days,
        notes: "Pēc ēšanas"
      }
    }
  end

  describe "Autorizācija un apskate" do
    it "neļauj neautentificētam lietotājam apskatīt kursus" do
      get "/medications"
      expect(response).to redirect_to(new_user_session_path)
    end

    it "atļauj apskatīt savus medikamentu kursus" do
      sign_in user
      course = create(:medication_course, pet: pet)

      get "/medications"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(course.medication.name)
    end

    it "nerāda cita lietotāja medikamentu kursus" do
      sign_in user
      create(
        :medication_course,
        pet: other_pet,
        medication: create(:medication, name: "Cita lietotāja medikaments")
      )

      get "/medications"

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Cita lietotāja medikaments")
    end

    it "neļauj apskatīt cita lietotāja kursa rediģēšanas formu" do
      sign_in user
      course = create(:medication_course, pet: other_pet)

      get "/medications/#{course.id}/edit"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "Kursa pievienošana" do
    before { sign_in user }

    it "veiksmīgi pievieno medikamentu kursu" do
      expect {
        post "/medications", params: valid_params
      }.to change(MedicationCourse, :count).by(1)

      expect(response).to redirect_to(medications_path)
      expect(MedicationCourse.last.pet).to eq(pet)
      expect(MedicationCourse.last.medication).to eq(medication)
    end

    it "nepievieno kursu bez obligātajiem datiem" do
      params = valid_params.deep_dup
      params[:medication_course][:dose] = nil

      expect {
        post "/medications", params: params
      }.not_to change(MedicationCourse, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj pievienot kursu cita lietotāja mājdzīvniekam" do
      params = valid_params.deep_dup
      params[:medication_course][:pet_id] = other_pet.id

      expect {
        post "/medications", params: params
      }.not_to change(MedicationCourse, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj piesaistīt cita mājdzīvnieka veterinārārsta apmeklējumu" do
      other_visit = create(:vet_visit, pet: other_pet)
      params = valid_params.deep_dup
      params[:medication_course][:vet_visit_id] = other_visit.id

      expect {
        post "/medications", params: params
      }.not_to change(MedicationCourse, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Kursa rediģēšana" do
    before { sign_in user }

    let!(:course) do
      create(:medication_course, pet: pet)
    end

    it "atļauj rediģēt savu medikamentu kursu" do
      patch "/medications/#{course.id}", params: {
        medication_course: {
          pet_id: pet.id,
          medication_id: course.medication_id,
          dose: "3 tabletes",
          frequency: "1 reizi dienā",
          start_date: Date.current,
          end_date: Date.current + 14.days,
          notes: "Atjaunotas piezīmes"
        }
      }

      expect(response).to redirect_to(medications_path)
      expect(course.reload.dose).to eq("3 tabletes")
      expect(course.notes).to eq("Atjaunotas piezīmes")
    end

    it "neļauj rediģēt cita lietotāja kursu" do
      other_course = create(
        :medication_course,
        pet: other_pet,
        medication: create(:medication, name: "Cita lietotāja medikaments")
      )

      patch "/medications/#{other_course.id}", params: {
        medication_course: {
          notes: "Nesankcionētas izmaiņas"
        }
      }

      expect(response).to have_http_status(:not_found)
      expect(other_course.reload.notes).not_to eq("Nesankcionētas izmaiņas")
    end

    it "noraida kursu, kura beigu datums ir pirms sākuma datuma" do
      patch "/medications/#{course.id}", params: {
        medication_course: {
          pet_id: pet.id,
          medication_id: course.medication_id,
          dose: "1 tablete",
          frequency: "1 reizi dienā",
          start_date: Date.current,
          end_date: Date.current - 1.day
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(course.reload.end_date).to eq(Date.current + 7.days)
    end
  end

  describe "Kursa dzēšana" do
    before { sign_in user }

    it "atļauj dzēst savu medikamentu kursu" do
      course = create(:medication_course, pet: pet)

      expect {
        delete "/medications/#{course.id}"
      }.to change(MedicationCourse, :count).by(-1)

      expect(response).to redirect_to(medications_path)
    end

    it "neļauj dzēst cita lietotāja kursu" do
      course = create(:medication_course, pet: other_pet)

      expect {
        delete "/medications/#{course.id}"
      }.not_to change(MedicationCourse, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end