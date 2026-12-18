require 'rails_helper'

RSpec.describe "vet_visit/index.html.erb", type: :view do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user, name: "Rex", species: "Suns") }

  before do
    assign(:pets, [pet])
    assign(:vet_visits, [])
    assign(:total_visits, 0)
    assign(:last_visit, nil)
    assign(:next_visit, nil)

    allow(view).to receive(:current_user).and_return(user)
  end

  describe "tukšs apmeklējumu saraksts" do
    it "attēlo paziņojumu, ja nav reģistrētu apmeklējumu" do
      render

      expect(rendered).to include("Nav reģistrētu apmeklējumu")
    end

    it "attēlo iespēju pievienot apmeklējumu" do
      render

      expect(rendered).to include("Pievienot apmeklējumu")
    end
  end

  describe "apmeklējumu attēlošana" do
    it "attēlo mājdzīvnieka un apmeklējuma informāciju" do
      visit = create(
        :vet_visit,
        pet: pet,
        veterinarian: "Jānis Bērziņš",
        clinic: "Dzīvnieku klīnika",
        diagnosis: "Profilaktiskā apskate",
        visit_date: Date.current - 1.day,
        status: "Noticis"
      )

      assign(:vet_visits, [visit])
      assign(:total_visits, 1)
      assign(:last_visit, visit)

      render

      expect(rendered).to include("REX")
      expect(rendered).to include("SUNS")
      expect(rendered).to include("Jānis Bērziņš")
      expect(rendered).to include("Dzīvnieku klīnika")
      expect(rendered).to include("Profilaktiskā apskate")
      expect(rendered).to include("Apmeklēts")
    end

    it "attēlo šodienas apmeklējuma statusu" do
      visit = create(
        :vet_visit,
        pet: pet,
        visit_date: Date.current
      )

      assign(:vet_visits, [visit])
      assign(:total_visits, 1)
      assign(:last_visit, visit)

      render

      expect(rendered).to include("Šodien")
    end

    it "attēlo plānota apmeklējuma statusu" do
      visit = create(
        :vet_visit,
        pet: pet,
        visit_date: Date.current + 2.days
      )

      assign(:vet_visits, [visit])
      assign(:total_visits, 1)
      assign(:next_visit, visit)

      render

      expect(rendered).to include("Plānots")
    end
  end
end