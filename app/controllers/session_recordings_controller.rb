class SessionRecordingsController < ApplicationController
  before_action :set_appointment
  before_action :set_record

  def create
    @recording = @consultation_record.session_recordings.build
    file = params.dig(:session_recording, :media_file)
    @recording.media_file.attach(file) if file.present?
    authorize @recording, policy_class: SessionRecordingPolicy

    if @recording.save
      respond_to do |format|
        format.html { redirect_to appointment_path(@appointment), notice: "Gravação enviada. Processamento iniciado." }
        format.turbo_stream
      end
    else
      redirect_to appointment_path(@appointment), alert: "Não foi possível enviar a gravação."
    end
  end

  def destroy
    @recording = @consultation_record.session_recordings.find(params[:id])
    authorize @recording, policy_class: SessionRecordingPolicy
    @recording.destroy
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to appointment_path(@appointment), notice: "Gravação removida." }
    end
  end

  private

  def set_appointment
    @appointment = current_user.appointments.find(params[:appointment_id])
  end

  def set_record
    @consultation_record = @appointment.consultation_record
  end
end
