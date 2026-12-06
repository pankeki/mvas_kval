FactoryBot.define do
  factory :medication_course do
    pet { nil }
    medication { nil }
    dose { "MyString" }
    frequency { "MyString" }
    start_date { "2026-12-04" }
    end_date { "2026-12-04" }
    notes { "MyText" }
  end
end
