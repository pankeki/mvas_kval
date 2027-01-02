class VetVisit < ApplicationRecord
  belongs_to :pet

  before_destroy :remove_unread_reminders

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

  validate :completed_visit_date_not_in_future

  after_update_commit :remove_unread_reminders,
                      if: -> { saved_change_to_visit_date? || (saved_change_to_status? && status == "Noticis") }

  private

  def completed_visit_date_not_in_future
    return unless status == "Noticis"
    return unless visit_date.present?

    if visit_date > Date.current
      errors.add(:base, :cannot_be_completed_before_date)
    end
  end

  def remove_unread_reminders
    Notification.where(
      vet_visit_id: id,
      read: false
    ).destroy_all
  end
end