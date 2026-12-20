# Numerologie

[English](README.md) | **Polski**

Prywatna aplikacja webowa w Ruby on Rails. Z imienia, daty i godziny urodzenia liczy zestaw wskaźników numerologicznych i rysuje je na diagramie SVG. Interfejs jest po polsku, a dostęp mają tylko użytkownicy z kontem założonym przez administratora.

> **Opis przygotowany przez AI.** Ten README napisał asystent AI (Claude, Anthropic) w grudniu 2026 na podstawie kodu źródłowego, historii git i konfiguracji repozytorium. Ma pomóc nowej osobie szybko zrozumieć projekt i bezpiecznie zacząć nad nim pracę. Opisane błędy zostały sprawdzone w kodzie. Zasady numerologiczne (co jest „poprawnym” wynikiem) warto jednak potwierdzić z autorem.

## Spis treści

- [Historia projektu](#historia-projektu)
- [Co robi aplikacja](#co-robi-aplikacja)
- [Architektura](#architektura)
- [Logika obliczeń](#logika-obliczeń)
- [Prace w toku: tryb „dzień osobisty”](#prace-w-toku-tryb-dzień-osobisty)
- [Uruchomienie lokalne](#uruchomienie-lokalne)
- [Konfiguracja](#konfiguracja)
- [Testy](#testy)
- [Wdrożenie](#wdrożenie)
- [Bezpieczeństwo i dane prywatne](#bezpieczeństwo-i-dane-prywatne)
- [Do wdrożenia i poprawy](#do-wdrożenia-i-poprawy)

## Historia projektu

Cały kod napisał jeden autor, **Marcin Zadka** ([@mrz944](https://github.com/mrz944)), w historii git podpisany jako „MZ”. Rdzeń aplikacji powstał w ok. 10 dni w sierpniu 2023. Potem projekt był już tylko utrzymywany.

| Okres | Co powstało |
| --- | --- |
| lipiec 2025 | Alternatywny tryb obliczeń „Dzień osobisty”: migracja, pole w formularzu, zmiany w serwisie (w toku, zob. niżej) |
| 5 marca 2024 | Korekta wzoru obliczeń numerologicznych |
| 24–26 sierpnia 2023 | Logowanie (Devise) bez rejestracji, wyniki widoczne tylko dla właściciela, polityka prywatności, podpowiedzi przy skrótach, polskie komunikaty, szlif układu strony |
| 18–22 sierpnia 2023 | Numerologia imienia (klasyczna i chaldejska), walidacja, refaktoryzacja serwisu, font Iowan Old Style, testy RSpec serwisu |
| 17 sierpnia 2023 | Start projektu: szkielet Rails, serwis obliczeń, generator SVG, Tailwind, wdrożenie na Fly.io |

## Co robi aplikacja

- **Użytkownicy:** zamknięte grono osób. Nie ma publicznej rejestracji. Logowanie przez e-mail i hasło (Devise).
- **Główny przepływ:** logowanie → formularz (nazwa, data i godzina, tryb obliczeń) → przycisk „Oblicz” → strona wyniku z diagramem i liczbami.
- **Strona główna** (`/`) to od razu formularz nowego obliczenia. Każdy wynik zapisuje się w bazie i widzi go tylko jego właściciel.
- **Wynik zawiera:** diagram z cyklami duszy i cyklami rodowymi, drogę życia (DŻ), pełny wiek szamański (PWS), wielką liczbę daru (WLD) oraz liczby duszy, osobowości i celu (LD, LO, LC) w numerologii klasycznej i chaldejskiej.

## Architektura

To mały monolit Rails: 2 modele, 1 główny kontroler i 2 serwisy, bez zadań w tle i bez zewnętrznych API. **Wyniki nie są zapisywane w bazie.** W bazie są tylko dane wejściowe, a wynik liczy się od nowa przy każdym otwarciu strony.

```mermaid
flowchart LR
    B[Przeglądarka<br/>formularz i wynik] -->|żądanie| C[NumerologiesController<br/>Devise: tylko zalogowani]
    C <-->|zapis / odczyt| DB[(PostgreSQL<br/>users, numerologies)]
    C -->|akcja show| S[NumerologyService<br/>wszystkie obliczenia]
    S --> G[SvgGeneratorService<br/>wypełnia numerology.svg]
    G --> V[Widok show<br/>diagram SVG i liczby]
    V -->|HTML| B
```

| Warstwa | Technologia / plik |
| --- | --- |
| Język i framework | Ruby 3.2.2, Rails 7.0.7 |
| Baza danych | PostgreSQL; tabele `users` i `numerologies` |
| Logowanie | Devise: tylko logowanie i walidacja (bez rejestracji i resetu hasła) |
| Front | ERB, Tailwind CSS, Hotwire (Turbo, Stimulus), importmap; font Iowan Old Style |
| Logika | `app/services/numerology_service.rb`, `app/services/svg_generator_service.rb` |
| Szablon diagramu | `app/templates/numerology.svg` (źródło: `numerology.sketch`) |
| Testy | RSpec (`spec/`); nieaktualny Minitest w `test/` |
| Infrastruktura | Docker, Fly.io, Sentry |

Najważniejsze pliki:

```
app/
  controllers/numerologies_controller.rb  # CRUD obliczeń, sprawdzanie właściciela
  models/numerology.rb                    # nazwa, data, tryb obliczeń, data dnia osobistego
  models/user.rb                          # Devise
  services/numerology_service.rb          # cała numerologia (bez zależności od bazy)
  services/svg_generator_service.rb       # wpisuje wyniki w szablon SVG (Nokogiri)
  templates/numerology.svg                # szablon diagramu, pola po id (np. soul_cycle_1_1)
  views/numerologies/                     # formularz, wynik (_numerology.html.erb)
spec/services/numerology_service_spec.rb  # testy wzorów na przykładowej dacie
```

## Logika obliczeń

Cała numerologia jest w jednej klasie, `NumerologyService`. Nie zależy od bazy danych: dostaje imię, datę i tryb, a zwraca hash z wynikami. To najważniejszy i najlepiej przetestowany plik w projekcie.

Podstawowa operacja to **redukcja**: sumowanie cyfr liczby, aż wynik spadnie poniżej 10 albo trafi na liczbę mistrzowską (11, 22, …, 99). Metoda `reduce` zwraca całą ścieżkę, np. `[32, 5]`. Widoki pokazują zwykle pierwszy i ostatni element.

| Wskaźnik (klucz w hashu) | W interfejsie | Z czego liczony |
| --- | --- | --- |
| `life_path` | DŻ – droga życia | suma cyfr DDMMRRRR |
| `incarnation_key` | diagram | suma cyfr DDMM (w trybie „dzień osobisty” inny wzór) |
| `incarnation_key_negative` | diagram | różnica dnia i miesiąca |
| `soul_cycles`, `family_cycles` | diagram | klucz inkarnacji + kolejne cyfry roku, godziny i minuty, potem sumy parami (8 → 4 → 2 → 1) |
| `full_shaman_age` | PWS – pełny wiek szamański | różnica i suma ostatnich cykli duszy i rodowych |
| `full_gift_number` (+ `_negative`) | WLD – wielka liczba daru | liczba daru z cykli + dwie ostatnie cyfry roku |
| `incarnation_cross` | druga liczba przy DŻ | droga życia minus klucz inkarnacji |
| `classic_numerology`, `chaldean_numerology` | LD, LO, LC | litery imienia: samogłoski (dusza), spółgłoski (osobowość), wszystkie (cel) |
| `destiny_number`, `turning_points`, `gift_number` | nie są wyświetlane | liczone, ale nieużywane w widokach |

Serwis zna też drugi układ diagramu, `:circle_mechanics` („mechanika koła”), ale aplikacja zawsze używa `:primal_matrix` („pierwotna matryca stworzenia”).

### Graf obliczeń

Kolejność obliczeń w `NumerologyService#call`: od daty urodzenia, przez wartości pośrednie, do wyników pokazywanych w aplikacji. Liczby w węzłach to przykład z testu (14.04.1994, 18:50), a zapis `32 → 5` oznacza kolejne kroki redukcji.

- **niebieskie** – wyniki pokazywane w aplikacji (DŻ, PWS, WLD, diagram),
- **białe, przerywane** – wartości pośrednie albo liczone, ale niewyświetlane,
- **żółte** – dane tylko dla alternatywnego trybu „dzień osobisty” (linia kropkowana: zastępuje wzór domyślny).

```mermaid
flowchart TD
    subgraph WE["Dane wejściowe · przykład: 14.04.1994, 18:50"]
        D["Data i godzina urodzenia<br/>DD.MM.RRRR GG:MM"]
        P["Data dnia osobistego<br/>tylko tryb alternatywny"]
    end

    D --> GCN["<b>gift_connecting_number</b><br/>RR<br/>94 → 13 → 4"]
    D --> DN["<b>destiny_number</b><br/>Σ cyfr RRRR<br/>23 → 5"]
    D --> LP["<b>life_path</b> · DŻ<br/>Σ cyfr DDMMRRRR<br/>32 → 5"]
    D --> IK["<b>incarnation_key</b><br/>Σ cyfr DDMM<br/>9"]
    D --> IKN["<b>incarnation_key_negative</b><br/>|DD − MM|<br/>10"]
    P -. "dzien_osobisty" .-> IK
    P -. "dzien_osobisty" .-> IKN

    LP --> TP["<b>turning_points</b><br/>4 punkty zwrotne<br/>wiek 0, 31, 40, 49"]
    LP --> IC["<b>incarnation_cross</b><br/>druga liczba DŻ<br/>DŻ − IK = 23 → 5"]
    IK --> IC
    IK --> SC["<b>soul_cycles</b> · diagram<br/>IK + cyfry RRRRGGMM<br/>8 → 4 → 2 → 1<br/>S4 = 255"]
    IKN --> FC["<b>family_cycles</b> · diagram<br/>IKN + cyfry RRRRGGMM<br/>8 → 4 → 2 → 1<br/>F4 = 263"]

    SC --> GN["<b>gift_number</b><br/>ostatni cykl I poziomu<br/>46 → 10 → 1"]
    SC --> PWS["<b>full_shaman_age</b> · PWS<br/>|S4 − F4| i S4 + F4<br/>8 i 518"]
    FC --> PWS

    GCN --> FGN["<b>full_gift_number</b> · WLD<br/>GCN + GN<br/>140 → 5"]
    GN --> FGN
    GCN --> FGNN["<b>full_gift_number_negative</b><br/>WLD · |GCN − GN|<br/>48 → 12 → 3"]
    GN --> FGNN

    classDef input fill:#f3f4f6,stroke:#6b7280,color:#111827
    classDef shown fill:#dbeafe,stroke:#2563eb,color:#111827
    classDef hidden fill:#ffffff,stroke:#9ca3af,stroke-dasharray:4 3,color:#4b5563
    classDef alt fill:#fef3c7,stroke:#d97706,stroke-dasharray:4 3,color:#111827
    class D input
    class P alt
    class LP,SC,FC,FGN,FGNN,PWS,IC shown
    class IK,IKN,DN,GCN,GN,TP hidden
    style WE fill:#fafafa,stroke:#d1d5db,color:#111827
```

**Piramida cykli.** Cykle duszy i cykle rodowe liczy się tak samo, różnią się tylko punktem startu (`incarnation_key` albo `incarnation_key_negative`). Na I poziomie do wartości startowej dodaje się narastająco kolejne cyfry roku, godziny i minuty (`RRRRGGMM`). Na każdym kolejnym poziomie sumuje się sąsiednie pary. Te 15 liczb trafia do pól diagramu SVG (`soul_cycle_1_1` … `soul_cycle_4`). Przykład dla cykli duszy:

```mermaid
flowchart TD
    subgraph L1["I poziom: 9 + kolejne cyfry 1 9 9 4 · 1 8 · 5 0, narastająco"]
        A1["10"]
        A2["19"]
        A3["28"]
        A4["32"]
        A5["33"]
        A6["41"]
        A7["46"]
        A8["46"]
    end
    A1 & A2 --> B1["29"]
    A3 & A4 --> B2["60"]
    A5 & A6 --> B3["74"]
    A7 & A8 --> B4["92"]
    B1 & B2 --> C1["89"]
    B3 & B4 --> C2["166"]
    C1 & C2 --> D1["255<br/>IV poziom (S4)"]
```

**Numerologia imienia.** Każda litera ma wartość z tabeli klasycznej (`CLASSIC_NUMEROLOGY_MAP`) albo chaldejskiej (`CHALDEAN_NUMEROLOGY_MAP`). Obie tabele znają tylko litery a–z, dlatego polskie znaki powodują błąd (zob. [Do wdrożenia i poprawy](#do-wdrożenia-i-poprawy)). Przykład dla imienia z testu:

```mermaid
flowchart LR
    N["Imię i nazwisko<br/>małe litery, bez spacji<br/>tylko a–z"] --> V["samogłoski<br/>a e i o u"]
    N --> C["spółgłoski<br/>pozostałe litery, także y"]
    V --> LD["<b>LD</b> · liczba duszy<br/>klas. 12 → 3<br/>chald. 4"]
    V --> LC["<b>LC</b> · liczba celu<br/>klas. 47 → 11<br/>chald. 31 → 4"]
    C --> LC
    C --> LO["<b>LO</b> · liczba osobowości<br/>klas. 35 → 8<br/>chald. 27 → 9"]

    classDef input fill:#f3f4f6,stroke:#6b7280,color:#111827
    classDef shown fill:#dbeafe,stroke:#2563eb,color:#111827
    classDef hidden fill:#ffffff,stroke:#9ca3af,stroke-dasharray:4 3,color:#4b5563
    class N input
    class V,C hidden
    class LD,LO,LC shown
```


## Prace w toku: tryb „dzień osobisty”

W lipcu 2025 zaczęły się prace nad **alternatywnym** trybem obliczeń. Jest w repozytorium, ale traktuj go jako eksperymentalny. W kodzie oznaczają go komentarze `ALTERNATYWA`.

| Tryb (`calculation_mode`) | Status | Opis |
| --- | --- | --- |
| `cykl_formujacy` | domyślny, sprawdzony | pierwotny sposób liczenia; mają go wszystkie istniejące rekordy |
| `dzien_osobisty` | alternatywa, w toku | wymaga drugiej daty (`personal_day_datetime`); zmienia klucz inkarnacji i jego aspekt ujemny, a przez to wszystkie cykle |

Co obejmuje ta zmiana:

- migracja `db/migrate/20250723092310_add_calculation_mode_to_numerologies.rb` (kolumny `calculation_mode` z domyślną wartością `cykl_formujacy` i `personal_day_datetime`),
- `enum` i walidacja w `app/models/numerology.rb`,
- pole wyboru trybu w `app/views/numerologies/_form.html.erb` (opisane w interfejsie jako „eksperymentalny”),
- nowe gałęzie w `NumerologyService#incarnation_key` i `#incarnation_key_negative`.

Do ustalenia z autorem przed uznaniem trybu za gotowy:

1. Klucz inkarnacji sumuje **nieskrócone** wartości (`.first`). Przykład: 29.09 daje 20 + 20 = 40 zamiast 2 + 2 = 4. Jeśli zamysłem była suma wartości skróconych, trzeba użyć `.last`.
2. Przy dużym kluczu `incarnation_cross` wychodzi ujemny. Przykład: urodzenie 29.09.2000 i dzień osobisty 29.09 dają −18.
3. Aspekt ujemny klucza liczony jest wyłącznie z daty dnia osobistego, bez daty cyklu formującego. Trzeba potwierdzić, że tak ma być.
4. Brakuje testów RSpec dla tego trybu.

## Uruchomienie lokalne

Wymagania: Ruby 3.2.2 (`.ruby-version`), PostgreSQL 14+ i Bundler.

```bash
bundle install
bin/rails db:prepare     # tworzy bazę, migruje i wczytuje db/seeds.rb
bin/dev                  # serwer na http://localhost:3000 + tailwindcss:watch (Procfile.dev)
```

W środowisku development `db/seeds.rb` tworzy konto przykładowe `demo@example.com` z hasłem `password123`. Możesz podać własne dane:

```bash
SEED_USER_EMAIL=ja@example.com SEED_USER_PASSWORD='TajneHaslo123!' bin/rails db:seed
```

Konto można też założyć ręcznie w konsoli:

```ruby
# bin/rails console
User.create!(email: "ja@example.com", password: "TajneHaslo123!")
```

## Konfiguracja

W repozytorium nie ma żadnych haseł, kluczy ani danych dostępowych do serwerów. Wzorce konfiguracji:

| Plik | Do czego | W repozytorium |
| --- | --- | --- |
| `.env.example` | lista zmiennych środowiskowych z opisem | tak (wzór) |
| `fly.toml.example` | konfiguracja wdrożenia Fly.io | tak (wzór); `fly.toml` jest w `.gitignore` |
| `config/database.yml` | bazy development / test / production | tak; hasło produkcyjne tylko ze zmiennej |
| `config/credentials.yml.enc` | zaszyfrowane `secret_key_base` | tak (zaszyfrowane) |
| `config/master.key` | klucz do odszyfrowania credentials | **nie**; poproś autora albo wygeneruj nowe |
| `db/seeds.local.rb` | prawdziwe konta użytkowników | **nie**; plik prywatny, w `.gitignore` |

### Zmienne środowiskowe

| Zmienna | Gdzie potrzebna | Opis |
| --- | --- | --- |
| `RAILS_MASTER_KEY` | produkcja | klucz do `config/credentials.yml.enc` (zamiast pliku `config/master.key`) |
| `DATABASE_URL` | produkcja | adres bazy PostgreSQL; na Fly.io ustawia go `fly postgres attach` |
| `NUMEROLOGIE_DATABASE_PASSWORD` | produkcja (opcjonalnie) | hasło do bazy, jeśli nie używasz `DATABASE_URL` |
| `SENTRY_DSN` | produkcja (opcjonalnie) | raportowanie błędów; puste = Sentry wyłączony |
| `RAILS_MAX_THREADS` | opcjonalnie | wielkość puli połączeń z bazą (domyślnie 5) |
| `SEED_USER_EMAIL`, `SEED_USER_PASSWORD` | development | konto przykładowe z `db/seeds.rb` |

Przykład `.env` (Rails go nie wczytuje sam; użyj `export`, [direnv](https://direnv.net/) albo menedżera sekretów):

```bash
export RAILS_MASTER_KEY=0123456789abcdef0123456789abcdef
export DATABASE_URL=postgres://numerologie:haslo@localhost:5432/numerologie_production
export SENTRY_DSN=https://klucz@o000000.ingest.sentry.io/0000000
```

### Nowe credentials (gdy nie masz `master.key`)

```bash
rm config/credentials.yml.enc
EDITOR="code --wait" bin/rails credentials:edit   # tworzy nowy master.key i credentials
```

Nowy `master.key` przekaż na serwer jako `RAILS_MASTER_KEY`. Uwaga: zmiana `secret_key_base` wyloguje wszystkich użytkowników.

### Prawdziwe konta użytkowników

Konta produkcyjne zakłada się w pliku `db/seeds.local.rb`. `db/seeds.rb` wczytuje go automatycznie, jeśli istnieje. Plik jest w `.gitignore`.

```ruby
# db/seeds.local.rb (NIE commitować)
User.find_or_create_by!(email: "osoba@example.com") do |user|
  user.password = "SilneHaslo123!"
end
```

## Testy

```bash
bundle exec rspec
```

- `spec/services/numerology_service_spec.rb` sprawdza konkretne wyniki dla przykładowej daty (14.04.1994, 18:50). To główne zabezpieczenie przy zmianach wzorów: każda zmiana w serwisie powinna mieć test.
- **Spec jest częściowo nieaktualny.** Od zmiany wzoru z 5 marca 2024 (cykle rodowe liczone z aspektu ujemnego klucza, układ `:primal_matrix`) 2 oczekiwania nie zgadzają się z kodem: `family_cycles` (spec: ostatni cykl 292, kod: 263) i `full_shaman_age` (spec: `[37, 547]`, kod: `[8, 518]`). Wartości w specu odpowiadają staremu wzorowi, który w kodzie został jako `:circle_mechanics`. Pozostałe 13 oczekiwań się zgadza.
- Katalog `test/` (Minitest) to nieaktualny kod wygenerowany przez scaffold (fixtures bez użytkownika, brak logowania). Nie przechodzi i jest do usunięcia.
- Jeśli RSpec nie startuje z błędem `cannot load such file -- .../tailwindcss-rails...`, pomaga `bundle pristine tailwindcss-rails` albo ponowny `bundle install`.

## Wdrożenie

Produkcja działa na [Fly.io](https://fly.io) w regionie `waw` (Warszawa), z obrazu budowanego przez `Dockerfile`.

```bash
cp fly.toml.example fly.toml          # i wpisz nazwę swojej aplikacji w polu `app`
fly launch --no-deploy               # tylko przy pierwszym wdrożeniu nowej aplikacji
fly postgres create                  # baza, jeśli jeszcze jej nie ma
fly postgres attach <nazwa-bazy>     # ustawia DATABASE_URL
fly secrets set RAILS_MASTER_KEY=... SENTRY_DSN=...
fly deploy
```

- Przy każdym wydaniu automatycznie uruchamia się `bin/rails db:prepare` (`release_command` w `fly.toml`).
- Maszyny usypiają się bez ruchu (`min_machines_running = 0`), więc pierwsze wejście po przerwie trwa dłużej.
- Konta użytkowników na produkcji: `fly ssh console -C "/rails/bin/rails console"`.

Dostęp do istniejącej produkcji (Fly.io, Sentry, baza) trzeba dostać od autora. W repozytorium go nie ma.

## Bezpieczeństwo i dane prywatne

- Prawdziwe adresy e-mail i hasła użytkowników **nigdy** nie trafiają do repozytorium. Służy do tego `db/seeds.local.rb`.
- `config/master.key`, `.env*` i `fly.toml` są w `.gitignore`.
- Wczesna migracja `20230824071032_add_user_id_to_numerologies.rb` na pustej bazie tworzyła konto techniczne `default@example.com` ze stałym hasłem. Teraz hasło jest losowe. **Na istniejącej produkcji takie konto mogło powstać ze starym hasłem: trzeba je sprawdzić i usunąć albo zmienić mu hasło.**
- Hasła użytkowników, którzy dostali je jawnym tekstem (np. mailem), warto zmienić.

## Do wdrożenia i poprawy

Lista na podstawie przeglądu kodu z grudnia 2026, od najważniejszych.

### Błędy

- [ ] **Polskie litery w imieniu wywalają stronę wyniku.** Mapy liter w `NumerologyService` znają tylko a–z. Dla „Łukasz Żółć” albo „Anna-Maria” pojawia się `TypeError: nil can't be coerced into Integer` (`numerology_values`). Rozwiązanie: transliteracja (`I18n.transliterate`) i pomijanie znaków spoza mapy, plus test.
- [ ] **Lista `/numerologies` nie działa i pobiera rekordy wszystkich użytkowników.** `index` używa `Numerology.all`, a partial `_numerology.html.erb` wymaga zmiennych `svg` i `numerology_data`, których nie dostaje. Zawęzić do `current_user.numerologies` i dać osobny widok listy.
- [ ] `set_numerology` szuka rekordu globalnie i dopiero potem sprawdza właściciela. Prościej i bezpieczniej: `current_user.numerologies.find(params[:id])`.
- [ ] Tryb „dzień osobisty”: dokończyć według listy z sekcji [Prace w toku](#prace-w-toku-tryb-dzień-osobisty).
- [ ] Przełączanie pola „Dzień osobisty” w formularzu opiera się na `DOMContentLoaded`, które nie odpala przy nawigacji Turbo. Zastąpić kontrolerem Stimulus.
- [ ] W `_numerology.html.erb` jest jeden nadmiarowy `</div>`, który zamyka kontener strony.

### Bezpieczeństwo i utrzymanie

- [ ] Rails 7.0 i Ruby 3.2 nie dostają już poprawek bezpieczeństwa. Zaktualizować do Rails 7.2/8.0 i Ruby 3.3+ (oraz Puma 6+).
- [ ] Sprawdzić na produkcji konto `default@example.com` (sekcja [Bezpieczeństwo](#bezpieczeństwo-i-dane-prywatne)).
- [ ] Polityka prywatności jest dostępna tylko po zalogowaniu (globalne `authenticate_user!`). Dodać `skip_before_action :authenticate_user!` w `StaticPagesController`. Jej treść to ogólny szablon do dopasowania.
- [ ] Sentry śledzi wydajność 100% żądań (`traces_sample_rate = 1.0`). Przy większym ruchu obniżyć.
- [ ] Dodać `null: false` do kolumny `calculation_mode`.

### Testy

- [ ] Zaktualizować oczekiwania `family_cycles` i `full_shaman_age` w `numerology_service_spec.rb` do obecnego wzoru (po potwierdzeniu z autorem, że wzór `:primal_matrix` jest właściwy) i dodać osobny test dla `:circle_mechanics`.
- [ ] Usunąć nieaktualny katalog `test/` (Minitest) albo przepisać go na RSpec.
- [ ] Dodać testy: tryb „dzień osobisty”, polskie imiona, `SvgGeneratorService`, dostęp tylko do własnych rekordów (request spec).
- [ ] Dodać CI (np. GitHub Actions z PostgreSQL), żeby `rspec` uruchamiał się przy każdym pushu.

### Porządki

- [ ] Usunąć martwy kod: bloki `<% if false %>` w layoucie i w `show.html.erb`, nieużywany tryb `:circle_mechanics` (albo go udostępnić), urwane notatki na końcu `numerology_service.rb`.
- [ ] Przetłumaczyć napisy ze scaffoldu („Numerologies”, „prohibited this numerology from being saved”) i komunikaty Devise (`config/locales`, `config.i18n.default_locale = :pl`).
- [ ] Ustawić `config.time_zone = "Warsaw"`, jeśli godziny mają być interpretowane jako czas polski.
- [ ] Dodać nowe pola (`calculation_mode`, `personal_day_datetime`) do odpowiedzi JSON (`_numerology.json.jbuilder`).
- [ ] Opisać zasady numerologiczne (źródła, definicje wskaźników) w osobnym dokumencie: dziś są tylko w kodzie i w teście.
