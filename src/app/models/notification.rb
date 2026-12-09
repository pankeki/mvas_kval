class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :pet, optional: true
  belongs_to :vaccination, optional: true
  belongs_to :vet_visit, optional: true
  belongs_to :medication_course, optional: true

  validates :message, presence: true
end