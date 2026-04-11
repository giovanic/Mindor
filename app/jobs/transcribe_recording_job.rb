class TranscribeRecordingJob < ApplicationJob
  include ActionView::RecordIdentifier

  queue_as :default

  def perform(session_recording_id)
    recording = SessionRecording.find(session_recording_id)
    return unless recording.pending?

    recording.update!(processing_status: :transcribing)

    client = OpenAI::Client.new(
      access_token: Rails.application.credentials.dig(:groq, :api_key),
      uri_base: "https://api.groq.com/openai/v1/"
    )

    transcript_text = recording.media_file.open do |file|
      response = client.transcribe(
        parameters: {
          model: "whisper-large-v3-turbo",
          file: file,
          language: "pt",
          response_format: "text"
        }
      )
      response
    end

    consultation_record = recording.consultation_record
    consultation_record.update!(transcript: transcript_text)
    recording.update!(processing_status: :summarizing)

    broadcast_status(recording)

    GenerateSummaryJob.perform_later(recording.id)
  rescue => e
    recording&.update!(processing_status: :failed)
    Rails.logger.error "[TranscribeRecordingJob] Error: #{e.message}"
    broadcast_status(recording)
  end

  private

  def broadcast_status(recording)
    Turbo::StreamsChannel.broadcast_replace_to(
      "appointment_#{recording.consultation_record.appointment_id}",
      target: dom_id(recording),
      partial: "session_recordings/recording",
      locals: { recording: recording }
    )
  end
end
