FactoryBot.define do
  factory :pet do
    user { nil }
    name { "MyString" }
    species { "MyString" }
    breed { "MyString" }
    gender { "MyString" }
    birth_date { "2026-12-04" }
    microchip_number { "MyString" }
    photo { "MyString" }
  end
end
