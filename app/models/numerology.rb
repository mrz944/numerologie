class Numerology < ApplicationRecord
  belongs_to :user

  # Tryb obliczeń. 'cykl_formujacy' = domyślny, sprawdzony sposób liczenia.
  # 'dzien_osobisty' = ALTERNATYWA w toku (eksperymentalna), wymaga drugiej daty
  # (personal_day_datetime). Szczegóły: NumerologyService#incarnation_key i README.
  enum calculation_mode: { cykl_formujacy: 'cykl_formujacy', dzien_osobisty: 'dzien_osobisty' }

  validates :name, presence: true
  validates :datetime, presence: true
  validates :personal_day_datetime, presence: true, if: -> { dzien_osobisty? }
end
