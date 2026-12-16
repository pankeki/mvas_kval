class Pet < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  has_many :vaccinations, dependent: :destroy
  has_many :vet_visits, dependent: :destroy
  has_many :medication_courses, dependent: :destroy

  validates :name, presence: true, length: { maximum: 150 }
  validates :species, presence: true, length: { maximum: 100 }
  validates :breed, length: { maximum: 100 }, allow_blank: true

  validates :gender,
            inclusion: { in: ["tēviņš", "mātīte", "nav norādīts"] },
            allow_blank: true

  validates :microchip_number,
            length: { maximum: 15 },
            uniqueness: true,
            allow_blank: true

  validate :birth_date_not_in_future
  validate :image_format_and_size

  private

  def birth_date_not_in_future
    return if birth_date.blank?

    if birth_date > Date.current
      errors.add(:birth_date, "nedrīkst būt nākotnē")
    end
  end

  def image_format_and_size
    return unless image.attached?

    unless image.content_type&.start_with?("image/")
      errors.add(:image, "jābūt attēla formātā")
    end

    if image.byte_size > 10.megabytes
      errors.add(:image, "nedrīkst būt lielāks par 10 240 KB")
    end
  end
end