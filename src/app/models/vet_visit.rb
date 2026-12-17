class VetVisit < ApplicationRecord
  belongs_to :pet

  has_many :vaccinations, dependent: :destroy
  has_many :medication_courses, dependent: :nullify

  validates :visit_date, presence: true
  validates :status,
            presence: true,
            inclusion: { in: ["Plānots", "Noticis"] }

  validates :veterinarian, length: { maximum: 150 }, allow_blank: true
  validates :clinic, length: { maximum: 150 }, allow_blank: true

  validates :diagnosis, length: { maximum: 150 }, allow_blank: true
  validates :treatment, length: { maximum: 150 }, allow_blank: true
  validates :notes, length: { maximum: 1000 }, allow_blank: true

  after_update_commit :remove_unread_reminders,
                      if: -> { saved_change_to_status? && status == "Noticis" }

  private

  def remove_unread_reminders
    Notification.where(
      vet_visit_id: id,
      read: false
    ).destroy_all
  end
end
