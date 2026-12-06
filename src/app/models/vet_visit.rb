class VetVisit < ApplicationRecord
  belongs_to :pet

  validates :visit_date, presence: true
end