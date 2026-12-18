FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "test#{n}@example.com" }
    password { "Password123!" }
    first_name { "Testa" }
    last_name { "Lietotājs" }
    role { "owner" }
  end
end