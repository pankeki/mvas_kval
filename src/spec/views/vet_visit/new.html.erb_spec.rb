require 'rails_helper'

RSpec.describe "vet_visit/new.html.erb", type: :view do
  let(:user) { create(:user) }
  let(:pet) { create(:pet, user: user, name: "Rex") }

  before do
    assign(:vet_visit, VetVisit.new)
    assign(:pets, [pet])

    allow(view).to receive(:current_user).and_return(user)
  end

  it "attēlo apmeklējuma pievienošanas virsrakstu" do
    render

    expect(rendered).to include("Pievienot apmeklējumu")
    expect(rendered).to include("Apmeklējuma informācija")
  end

  it "attēlo mājdzīvnieka izvēles lauku" do
    render

    expect(rendered).to include("Mājdzīvnieks")
    expect(rendered).to include("Rex")
  end

  it "attēlo visus apmeklējuma ievades laukus" do
    render

    expect(rendered).to include("Apmeklējuma datums")
    expect(rendered).to include("Veterinārārsts")
    expect(rendered).to include("Veterinārā klīnika")
    expect(rendered).to include("Diagnoze")
    expect(rendered).to include("Ārstēšana")
    expect(rendered).to include("Piezīmes")
  end

  it "attēlo saglabāšanas un atcelšanas pogas" do
    render

    expect(rendered).to include("Saglabāt apmeklējumu")
    expect(rendered).to include("Atcelt")
  end

  it "attēlo validācijas kļūdas" do
    visit = VetVisit.new
    visit.errors.add(:veterinarian, "ir obligāts")

    assign(:vet_visit, visit)

    render

    expect(rendered).to include("Lūdzu, pārbaudi ievadītos datus:")
    expect(rendered).to include("ir obligāts")
  end
end