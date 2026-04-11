class ConsultationRecordsController < ApplicationController
  before_action :set_appointment
  before_action :set_record, only: %i[show edit update]

  def show
  end

  def new
    @consultation_record = @appointment.build_consultation_record
    authorize @consultation_record
  end

  def create
    @consultation_record = @appointment.build_consultation_record(record_params)
    authorize @consultation_record

    if @consultation_record.save
      @appointment.update!(status: :completed) if @appointment.scheduled?
      redirect_to appointment_path(@appointment), notice: "Registro criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @consultation_record.update(record_params)
      respond_to do |format|
        format.html { redirect_to appointment_path(@appointment), notice: "Registro atualizado." }
        format.turbo_stream
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_appointment
    @appointment = current_user.appointments.find(params[:appointment_id])
  end

  def set_record
    @consultation_record = @appointment.consultation_record
    authorize @consultation_record
  end

  def record_params
    params.require(:consultation_record).permit(:notes, :resources, :summary, :transcript)
  end
end
