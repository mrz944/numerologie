class CreateNumerologies < ActiveRecord::Migration[7.0]
  def change
    create_table :numerologies do |t|
      t.string :name
      t.datetime :datetime

      t.timestamps
    end
  end
end
