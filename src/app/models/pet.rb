class Pet < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  validates :name, presence: true
  validates :species, presence: true

  has_many :vaccinations, dependent: :destroy
  has_many :vet_visits, dependent: :destroy
  has_many :medication_courses, dependent: :destroy
end