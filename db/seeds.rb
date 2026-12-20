# Dane startowe. Aplikacja nie ma publicznej rejestracji, więc konta
# zakłada się tutaj albo w konsoli (`bin/rails console`).
#
# 1. Konto przykładowe, tylko w środowisku development:
#      SEED_USER_EMAIL=ja@example.com SEED_USER_PASSWORD=TajneHaslo123! bin/rails db:seed
#    Bez zmiennych powstaje konto demo@example.com z hasłem "password123".
#
# 2. Prawdziwe konta (np. produkcyjne) trzymaj w pliku db/seeds.local.rb.
#    Ten plik jest w .gitignore i NIGDY nie może trafić do repozytorium.

if Rails.env.development?
  email = ENV.fetch('SEED_USER_EMAIL', 'demo@example.com')
  password = ENV.fetch('SEED_USER_PASSWORD', 'password123')

  User.find_or_create_by!(email: email) do |user|
    user.password = password
  end
end

local_seeds = Rails.root.join('db', 'seeds.local.rb')
load local_seeds if File.exist?(local_seeds)
