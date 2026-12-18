require "rails_helper"
include ActionDispatch::TestProcess

RSpec.describe "Mājdzīvnieku pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:pet) { create(:pet, user: user) }

  describe "Autorizācija" do
    it "neļauj apskatīt cita lietotāja mājdzīvnieku" do
      sign_in user
      other_pet = create(:pet, user: other_user)

      get "/pets/#{other_pet.id}"

      expect(response).to have_http_status(:not_found)
    end

    it "atļauj autentificētam lietotājam apskatīt savus mājdzīvniekus" do
      sign_in user
      pet

      get "/pets"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(pet.name)
    end
  end

  describe "Mājdzīvnieka pievienošana" do
    before { sign_in user }

    it "veiksmīgi pievieno mājdzīvnieku" do
      expect {
        post "/pets", params: {
          pet: {
            name: "Rex",
            species: "Suns",
            breed: "Labradors",
            gender: "tēviņš",
            birth_date: Date.current - 2.years
          }
        }
      }.to change(Pet, :count).by(1)

      expect(response).to redirect_to(pets_path)
      expect(Pet.last.user).to eq(user)
    end

    it "nepievieno mājdzīvnieku bez nosaukuma" do
      expect {
        post "/pets", params: {
          pet: {
            name: "",
            species: "Suns"
          }
        }
      }.not_to change(Pet, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "Mājdzīvnieka apskate" do
    it "atļauj apskatīt savu mājdzīvnieku" do
      sign_in user

      get "/pets/#{pet.id}"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(pet.name)
    end

    it "neļauj apskatīt cita lietotāja mājdzīvnieku" do
      sign_in user
      other_pet = create(:pet, user: other_user)

      get "/pets/#{other_pet.id}"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "Mājdzīvnieka labošana" do
    before { sign_in user }

    it "atļauj labot savu mājdzīvnieku" do
      patch "/pets/#{pet.id}", params: {
        pet: { name: "Jaunais vārds" }
      }

      expect(response).to redirect_to(pet_path(pet))
      expect(pet.reload.name).to eq("Jaunais vārds")
    end

    it "neļauj labot cita lietotāja mājdzīvnieku" do
      other_pet = create(:pet, user: other_user)

      patch "/pets/#{other_pet.id}", params: {
        pet: { name: "Mainīts vārds" }
      }

      expect(response).to have_http_status(:not_found)
      expect(other_pet.reload.name).not_to eq("Mainīts vārds")
    end
  end

  describe "Mājdzīvnieka dzēšana" do
    before { sign_in user }

    it "atļauj dzēst savu mājdzīvnieku" do
      pet

      expect {
        delete "/pets/#{pet.id}"
      }.to change(Pet, :count).by(-1)

      expect(response).to redirect_to(pets_path)
    end

    it "neļauj dzēst cita lietotāja mājdzīvnieku" do
      other_pet = create(:pet, user: other_user)

      delete "/pets/#{other_pet.id}"

      expect(response).to have_http_status(:not_found)
      expect(Pet.exists?(other_pet.id)).to be true
    end
  end


  describe "Mājdzīvnieka attēla augšupielāde" do
    before { sign_in user }

    it "atļauj augšupielādēt derīgu attēlu" do
      image = fixture_file_upload(
        Rails.root.join("spec/fixtures/files/test_image.png"),
        "image/png"
      )

      post "/pets", params: {
        pet: {
          name: "Rex",
          species: "Suns",
          image: image
        }
      }

      expect(Pet.last.image).to be_attached
    end

    it "noraida failu, kas nav attēls" do
      file = fixture_file_upload(
        Rails.root.join("spec/fixtures/files/test_file.txt"),
        "text/plain"
      )

      expect {
        post "/pets", params: {
          pet: {
            name: "Rex",
            species: "Suns",
            image: file
          }
        }
      }.not_to change(Pet, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end