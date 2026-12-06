FactoryBot.define do
  factory :vet_visit do
    pet { nil }
    visit_date { "2026-12-04" }
    veterinarian { "MyString" }
    clinic { "MyString" }
    diagnosis { "MyText" }
    treatment { "MyText" }
    notes { "MyText" }
  end
end
