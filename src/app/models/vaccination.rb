class Vaccination < ApplicationRecord
  belongs_to :pet
  belongs_to :vaccine

  validates :vaccination_date, presence: true
end