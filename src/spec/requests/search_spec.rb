require "rails_helper"

RSpec.describe "Meklēšana", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:owner) { create(:user) }
  let(:other_owner) { create(:user) }
  let(:admin) { create(:user, role: "admin") }

  def search(query)
    get "/search",
        params: { q: query },
        headers: {
          "Accept" => "text/html",
          "X-Requested-With" => "XMLHttpRequest"
        }
  end

  describe "Autentifikācija" do
    it "neļauj meklēt neautentificētiem lietotājiem" do
      search("suns")

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "Mājdzīvnieka īpašnieka meklēšana" do
    before { sign_in owner }

    it "atrod lietotājam piederošos mājdzīvniekus" do
      create(:pet, user: owner, name: "Reksis")
      search("Reksis")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Reksis")
    end

    it "neparāda citiem lietotājiem piederošos mājdzīvniekus" do
      create(:pet, user: other_owner, name: "SvešaisMājdzīvnieks")
      search("SvešaisMājdzīvnieks")

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("SvešaisMājdzīvnieks")
    end

    it "atrod vakcinācijas pēc vakcīnas nosaukuma" do
      pet = create(:pet, user: owner, name: "VakcīnasMājdzīvnieks")
      vaccine = create(:vaccine, name: "PretParvoTest")
      vet_visit = create(:vet_visit, pet: pet)

      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      search("PretParvoTest")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("PretParvoTest")
    end

    it "atrod veterinārārsta apmeklējumus pēc veterinārārsta vārda" do
      pet = create(:pet, user: owner)
      create(
        :vet_visit,
        pet: pet,
        veterinarian: "TestaVeterinārārsts"
      )

      search("TestaVeterinārārsts")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("TestaVeterinārārsts")
    end

    it "atrod medikamentu lietošanas kursus pēc medikamenta nosaukuma" do
      pet = create(:pet, user: owner)
      medication = create(:medication, name: "TestaMedikaments")

      create(
        :medication_course,
        pet: pet,
        medication: medication
      )

      search("TestaMedikaments")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("TestaMedikaments")
    end

    it "neparāda citiem lietotājiem piederošās vakcinācijas" do
      pet = create(:pet, user: other_owner)
      vaccine = create(:vaccine, name: "SvešaVakcīna")
      vet_visit = create(:vet_visit, pet: pet)

      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      search("SvešaVakcīna")

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("SvešaVakcīna")
    end

    it "neparāda citiem lietotājiem piederošos veterinārārsta apmeklējumus" do
      pet = create(:pet, user: other_owner)
      create(
        :vet_visit,
        pet: pet,
        veterinarian: "SvešaisVeterinārārsts"
      )

      search("SvešaisVeterinārārsts")

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("SvešaisVeterinārārsts")
    end

    it "neparāda citiem lietotājiem piederošos medikamentu lietošanas kursus" do
      pet = create(:pet, user: other_owner)
      medication = create(:medication, name: "SvešsMedikaments")

      create(
        :medication_course,
        pet: pet,
        medication: medication
      )

      search("SvešsMedikaments")

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("SvešsMedikaments")
    end
  end

  describe "Administratora meklēšana" do
    before { sign_in admin }

    it "atrod lietotājus pēc e-pasta adreses" do
      create(
        :user,
        first_name: "Meklētais",
        last_name: "Lietotājs",
        email: "mekletais@example.com"
      )

      search("mekletais@example.com")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("mekletais@example.com")
    end

    it "atrod citiem lietotājiem piederošos mājdzīvniekus" do
      create(:pet, user: other_owner, name: "AdminMeklētais")
      search("AdminMeklētais")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("AdminMeklētais")
    end

    it "atrod citiem lietotājiem piederošās vakcinācijas" do
      pet = create(:pet, user: other_owner)
      vaccine = create(:vaccine, name: "AdminVakcīna")
      vet_visit = create(:vet_visit, pet: pet)

      create(
        :vaccination,
        pet: pet,
        vaccine: vaccine,
        vet_visit: vet_visit
      )

      search("AdminVakcīna")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("AdminVakcīna")
    end

    it "atrod citiem lietotājiem piederošos veterinārārsta apmeklējumus" do
      pet = create(:pet, user: other_owner)

      create(
        :vet_visit,
        pet: pet,
        veterinarian: "AdminVeterinārārsts"
      )

      search("AdminVeterinārārsts")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("AdminVeterinārārsts")
    end

    it "atrod citiem lietotājiem piederošos medikamentu lietošanas kursus" do
      pet = create(:pet, user: other_owner)
      medication = create(:medication, name: "AdminMedikaments")

      create(
        :medication_course,
        pet: pet,
        medication: medication
      )

      search("AdminMedikaments")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("AdminMedikaments")
    end
  end

  describe "Meklēšana bez ievadīta vaicājuma" do
    before { sign_in owner }

    it "neatgriež rezultātus, ja meklēšanas lauks ir tukšs" do
      create(:pet, user: owner, name: "Reksis")
      search("")

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Reksis")
    end
  end
end