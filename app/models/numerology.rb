class Numerology < ApplicationRecord
  validates :name, presence: true
  validates :datetime, presence: true
end
