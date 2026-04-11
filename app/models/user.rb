class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :availabilities, dependent: :destroy
  has_many :patients, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_one_attached :avatar

  SPECIALIZATIONS = %w[
    Clínica\ Geral
    Psicologia
    Pediatria
    Cardiologia
    Dermatologia
    Ginecologia
    Ortopedia
    Neurologia
    Psiquiatria
    Outro
  ].freeze

  validates :name, presence: true
  validates :specialization, inclusion: { in: SPECIALIZATIONS }, allow_blank: true
  validates :consultation_value, numericality: { greater_than: 0 }, allow_nil: true

  def upcoming_appointments
    appointments.scheduled_or_confirmed.where("scheduled_at >= ?", Time.current).order(:scheduled_at)
  end

  def todays_appointments
    appointments.where(scheduled_at: Time.current.all_day).order(:scheduled_at)
  end
end
