class Notification < ApplicationRecord
  self.inheritance_column = :_type_disabled

  belongs_to :user
  belongs_to :pet, optional: true
  belongs_to :vaccination, optional: true
  belongs_to :vet_visit, optional: true
  belongs_to :medication_course, optional: true

  validates :message,length: { maximum: 100 }, presence: true

  validates :read, inclusion: { in: [true, false] }

  validates :title,
            presence: true,
            length: { maximum: 150 }

  validates :type,
            presence: true,
            length: { maximum: 50 }

  validates :status,
            presence: true,
            length: { maximum: 20 }
end