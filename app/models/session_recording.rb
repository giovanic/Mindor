class SessionRecording < ApplicationRecord
  belongs_to :consultation_record
  has_one_attached :media_file

  enum :processing_status, {
    pending: 0,
    transcribing: 1,
    summarizing: 2,
    completed: 3,
    failed: 4
  }

  validates :media_file, presence: true

  after_create_commit :enqueue_transcription

  def processing?
    transcribing? || summarizing?
  end

  private

  def enqueue_transcription
    TranscribeRecordingJob.perform_later(id)
  end
end
