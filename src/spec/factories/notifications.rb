FactoryBot.define do
  factory :notification do
    user { nil }
    message { "MyText" }
    read { false }
    title { "Atgādinājums" }
    type { "vaccination" }
    sent_at { Time.current }
  end
end