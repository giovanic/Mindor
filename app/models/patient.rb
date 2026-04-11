class Patient < ApplicationRecord
  belongs_to :user
  has_many :emergency_contacts, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_one_attached :avatar

  has_paper_trail

  encrypts :cpf, deterministic: true
  encrypts :medical_history

  GENDERS = %w[Masculino Feminino Prefiro\ não\ informar].freeze
  BLOOD_TYPES = %w[A+ A- B+ B- AB+ AB- O+ O-].freeze

  validates :name, presence: true
  validates :gender, inclusion: { in: GENDERS }, allow_blank: true
  validates :blood_type, inclusion: { in: BLOOD_TYPES }, allow_blank: true

  scope :for_user, ->(user) { where(user: user) }
  scope :search_by_name, ->(q) { where("name ILIKE ?", "%#{q}%") }

  def age
    return unless date_of_birth
    today = Date.current
    years = today.year - date_of_birth.year
    years -= 1 if today < date_of_birth + years.years
    years
  end

  def last_appointment
    appointments.order(scheduled_at: :desc).first
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[name created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end
end
