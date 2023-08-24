class Numerology < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :datetime, presence: true
end
