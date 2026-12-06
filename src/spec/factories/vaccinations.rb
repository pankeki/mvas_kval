FactoryBot.define do
  factory :vaccination do
    pet { nil }
    vaccine { nil }
    vaccination_date { "2026-12-04" }
    next_vaccination_date { "2026-12-04" }
    notes { "MyText" }
  end
end
