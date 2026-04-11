class GenerateSummaryJob < ApplicationJob
  include ActionView::RecordIdentifier

  queue_as :default

  SYSTEM_PROMPT = <<~PROMPT.freeze
    Você é um assistente médico especializado em resumir sessões clínicas.
    Com base na transcrição fornecida, gere um resumo estruturado em português com as seguintes seções:

    **Queixa principal:** (o motivo da consulta)
    **Tópicos discutidos:** (principais assuntos abordados)
    **Diagnóstico / Impressão clínica:** (se mencionado)
    **Orientações e recursos:** (o que foi prescrito ou recomendado)
    **Próximos passos:** (follow-ups, exames, próxima sessão)

    Seja objetivo, claro e mantenha confidencialidade. Não invente informações.
  PROMPT

  def perform(session_recording_id)
    recording = SessionRecording.find(session_recording_id)
    consultation_record = recording.consultation_record
    return if consultation_record.transcript.blank?

    client = OpenAI::Client.new(
      access_token: Rails.application.credentials.dig(:groq, :api_key),
      uri_base: "https://api.groq.com/openai/v1/"
    )

    response = client.chat(
      parameters: {
        model: "llama-3.3-70b-versatile",
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: "Transcrição da sessão:\n\n#{consultation_record.transcript}" }
        ],
        max_tokens: 1000,
        temperature: 0.3
      }
    )

    summary = response.dig("choices", 0, "message", "content")
    consultation_record.update!(summary: summary)
    recording.update!(processing_status: :completed)

    broadcast_update(recording, consultation_record)
  rescue => e
    recording&.update!(processing_status: :failed)
    Rails.logger.error "[GenerateSummaryJob] Error: #{e.message}"
  end

  private

  def broadcast_update(recording, record)
    Turbo::StreamsChannel.broadcast_replace_to(
      "appointment_#{record.appointment_id}",
      target: dom_id(recording),
      partial: "session_recordings/recording",
      locals: { recording: recording }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "appointment_#{record.appointment_id}",
      target: "consultation_record_summary",
      partial: "consultation_records/summary",
      locals: { record: record }
    )
  end
end
