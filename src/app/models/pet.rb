class Pet < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  has_many :vaccinations, dependent: :destroy
  has_many :vet_visits, dependent: :destroy
  has_many :medication_courses, dependent: :destroy

  validates :name, presence: true, length: { maximum: 150 }

  # Atļauj tikai sistēmā paredzētās mājdzīvnieku sugas.
  validates :species,
            presence: true,
            inclusion: { in: ["Suns", "Kaķis", "Cits"] }

  validates :breed, length: { maximum: 100 }, allow_blank: true

  validates :gender,
            inclusion: { in: ["tēviņš", "mātīte", "nav norādīts"] },
            allow_blank: true

  # Mikročipa numuram jābūt tieši 15 cipariem un tam jābūt unikālam.
  validates :microchip_number,
            format: { with: /\A\d{15}\z/ },
            uniqueness: true,
            allow_blank: true

  # Pārbauda, lai dzimšanas datums nebūtu nākotnē.
  validate :birth_date_not_in_future
  validate :image_format_and_size

  private

  def birth_date_not_in_future
    return if birth_date.blank?

    if birth_date > Date.current
      errors.add(:birth_date, :in_future)
    end
  end

  # Attēlam atļauj tikai attēlu failus un ierobežo tā izmēru.
  def image_format_and_size
    return unless image.attached?

    unless image.content_type&.start_with?("image/")
      errors.add(:image, :invalid_format)
    end

    if image.byte_size > 10.megabytes
      errors.add(:image, :too_large)
    end
  end
end