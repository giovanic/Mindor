class ConsultationRecord < ApplicationRecord
  belongs_to :appointment
  has_many :session_recordings, dependent: :destroy

  has_paper_trail

  delegate :patient, :user, to: :appointment

  validates :appointment_id, uniqueness: true

  def has_ai_summary?
    summary.present?
  end

  def has_transcript?
    transcript.present?
  end
end
