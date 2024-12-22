FactoryBot.define do
  factory :user do
    email { "#{SecureRandom.uuid}@example.com" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    date_of_birth { Faker::Date.birthday(min_age: 15, max_age: 85) }
    zip_code { Faker::Address.zip_code.split('-').first }
    password { Faker::Internet.password }
    confirm_token { nil }
    confirm_token_generated_at { nil }
    confirmed_at { Time.current }

    trait :unconfirmed do
      confirm_token { SecureRandom.uuid }
      confirm_token_generated_at { Time.current }
      confirmed_at { nil }
    end
  end
end
