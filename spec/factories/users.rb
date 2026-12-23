FactoryBot.define do
  factory :user do
    email_address { "user@example.com" }
    password { "Password#123" }
    password_confirmation { password }
  end
end
