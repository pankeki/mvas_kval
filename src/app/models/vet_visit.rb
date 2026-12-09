class VetVisit < ApplicationRecord
  belongs_to :pet

  has_many :vaccinations, dependent: :destroy
  has_many :medication_courses, dependent: :nullify

  validates :visit_date, presence: true

  validates :veterinarian,
            presence: true,
            length: { maximum: 150 }

  validates :clinic,
            presence: true,
            length: { maximum: 150 }

  validates :diagnosis, length: { maximum: 150 }
  validates :treatment, length: { maximum: 150 }
  validates :notes, length: { maximum: 1000 }
end
