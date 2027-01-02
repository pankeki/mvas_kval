class User < ApplicationRecord
  # Iestata Devise moduļus lietotāju autentifikācijai, reģistrācijai, sesijas saglabāšanai un ievadīto datu pārbaudei.
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  # Nosaka paroles formātu – tai jāsatur vismaz viens mazais burts, viens lielais burts, viens cipars un viena speciālā rakstzīme.
  PASSWORD_FORMAT = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+\z/

  # Pirms jauna lietotāja datu pārbaudes piešķir noklusējuma lomu.
  before_validation :set_default_role, on: :create

  # Pārbauda, vai lietotāja vārds ir norādīts un nepārsniedz 100 rakstzīmes.
  validates :first_name, presence: true, length: { maximum: 100 }

  # Pārbauda, vai paroles garums nepārsniedz BCrypt 72 baitu ierobežojumu.
  validate :password_must_fit_bcrypt, if: :password_required?

  # Pārbauda, vai lietotāja uzvārds ir norādīts un nepārsniedz 100 rakstzīmes.
  validates :last_name, presence: true, length: { maximum: 100 }

  # Pārbauda, vai e-pasts ir norādīts, atbilst derīgam formātam un nepārsniedz 254 rakstzīmes.
  validates :email,
            presence: true,
            length: { maximum: 254 },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  # Atļauj izmantot tikai divas lietotāju lomas – owner un admin.
  validates :role, inclusion: { in: %w[owner admin] }

  # Pārbauda paroles atbilstību noteiktajam formātam, ja parole ir jāievada vai jāatjaunina.
  validates :password,
            format: { with: PASSWORD_FORMAT,
                      message: "jāsatur vismaz vienu lielo burtu, mazo burtu, ciparu un speciālo rakstzīmi" },
            if: :password_required?

  # Nosaka saistību ar mājdzīvniekiem un paziņojumiem.
  # Dzēšot lietotāju, tiek dzēsti arī ar viņu saistītie ieraksti.
  has_many :pets, dependent: :destroy
  has_many :notifications, dependent: :destroy

  def admin?
    # Pārbauda, vai lietotājam ir administratora loma.
    role == "admin"
  end

  private

  def set_default_role
    # Ja lietotājam nav norādīta loma, pēc noklusējuma piešķir owner lomu.
    self.role ||= "owner"
  end

  def password_must_fit_bcrypt
    # Neļauj saglabāt paroli, kas pārsniedz BCrypt pieļaujamos 72 baitus.
    if password.present? && password.bytesize > 72
      errors.add(:password, "nedrīkst pārsniegt 72 baitus")
    end
  end
end