FactoryBot.define do
  factory :vaccination do
    association :pet
    association :vaccine
    association :vet_visit

    vaccination_date { Date.current }
    next_vaccination_date { Date.current + 1.year }
    notes { "Testa piezīmes" }
  end
end