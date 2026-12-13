FactoryBot.define do
  factory :medication_course do
    association :pet
    association :medication

    dose { "1 tablete" }
    frequency { "1 reizi dienā" }
    start_date { Date.current }
    end_date { Date.current + 7.days }
    notes { "Testa piezīmes" }
  end
end