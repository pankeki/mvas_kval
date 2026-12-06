class Vaccine < ApplicationRecord
  validates :name, presence: true

  has_many :vaccinations, dependent: :restrict_with_error
end
