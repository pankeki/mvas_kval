class VetVisit < ApplicationRecord
  belongs_to :pet

  has_many :vaccinations, dependent: :destroy

  validates :visit_date, presence: true
end