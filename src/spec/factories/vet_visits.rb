FactoryBot.define do
  factory :vet_visit do
    association :pet

    visit_date { Date.current }
    veterinarian { "Testa veterinārārsts" }
    clinic { "Testa veterinārā klīnika" }
    diagnosis { "Testa diagnoze" }
    treatment { "Testa ārstēšana" }
    notes { "Testa piezīmes" }
    status { visit_date.present? && visit_date > Date.current ? "Plānots" : "Noticis" }
  end
end