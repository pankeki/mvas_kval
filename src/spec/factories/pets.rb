FactoryBot.define do
  factory :pet do
    association :user

    name { "Testa mājdzīvnieks" }
    species { "Suns" }
    breed { "Labradors" }
    gender { "tēviņš" }
    birth_date { Date.current - 2.years }
    microchip_number { nil }
  end
end