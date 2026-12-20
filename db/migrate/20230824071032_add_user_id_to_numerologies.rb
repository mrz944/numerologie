class AddUserIdToNumerologies < ActiveRecord::Migration[7.0]
  def up
    add_reference :numerologies, :user, null: true, foreign_key: true

    # If you want to associate all existing numerologies with a specific user
    User.reset_column_information
    # Uwaga: na pustej bazie tworzone jest konto techniczne. Hasło jest losowe,
    # żeby nie istniało konto ze znanym hasłem (wcześniej było tu stałe hasło).
    user = User.first || User.create!(email: 'default@example.com', password: SecureRandom.hex(32))
    Numerology.update_all(user_id: user.id)

    change_column_null :numerologies, :user_id, false
  end

  def down
    remove_reference :numerologies, :user, foreign_key: true
  end
end
