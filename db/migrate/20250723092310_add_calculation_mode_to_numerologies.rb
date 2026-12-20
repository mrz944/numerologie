class AddCalculationModeToNumerologies < ActiveRecord::Migration[7.0]
  # Alternatywny tryb obliczeń "dzień osobisty" (w toku). Istniejące rekordy
  # dostają domyślny tryb 'cykl_formujacy', więc ich wyniki się nie zmieniają.
  def change
    add_column :numerologies, :calculation_mode, :string, default: 'cykl_formujacy'
    add_column :numerologies, :personal_day_datetime, :datetime
  end
end
