class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  PASSWORD_FORMAT = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+\z/

  before_validation :set_default_role, on: :create

  validates :first_name, presence: true, length: { maximum: 100 }
  validates :last_name, presence: true, length: { maximum: 100 }
  validates :email, length: { maximum: 254 }
  validates :role, inclusion: { in: %w[owner admin] }
  validates :password,
            format: { with: PASSWORD_FORMAT,
                      message: "jāsatur vismaz vienu lielo burtu, mazo burtu, ciparu un speciālo rakstzīmi" },
            if: :password_required?

  has_many :pets, dependent: :destroy
  has_many :notifications, dependent: :destroy

  def admin?
    role == "admin"
  end

  private

  def set_default_role
    self.role ||= "owner"
  end
end
