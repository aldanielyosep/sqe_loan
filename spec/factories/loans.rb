FactoryBot.define do
  factory :loan do
    user_id { Faker::Alphanumeric.alpha(number: 10) }
    mrp { Faker::Number.between(from: 0, to: 100000) }
    dp { Faker::Number.between(from: 0, to: 100000) }
    vehicle_year { Faker::Number.between(from: 1970, to: Date.current.year) }
    police_number { Faker::Alphanumeric.alpha(number: 10) }
    machine_number { Faker::Alphanumeric.alpha(number: 10) }
    status { 0 }
  end
end
