class AppointmentsController < ApplicationController
  before_action :set_appointment, only: %i[show edit update destroy]

  def index
    authorize Appointment
    scope = policy_scope(Appointment).includes(:patient)
    scope = scope.where(patient_id: params[:patient_id]) if params[:patient_id].present?

    @q = scope.ransack(params[:q])
    @q.sorts = "scheduled_at desc" if @q.sorts.empty?
    @pagy, @appointments = pagy(:offset, @q.result, limit: 20)
  end

  def show
    @consultation_record = @appointment.consultation_record
    @payment = @appointment.payment
  end

  def new
    @appointment = current_user.appointments.build
    @appointment.patient_id = params[:patient_id] if params[:patient_id].present?
    @appointment.duration_minutes = 50
    authorize @appointment
    @patients = current_user.patients.order(:name)
  end

  def create
    @appointment = current_user.appointments.build(appointment_params)
    authorize @appointment

    if @appointment.save
      redirect_to @appointment, notice: "Consulta agendada com sucesso."
    else
      @patients = current_user.patients.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @patients = current_user.patients.order(:name)
  end

  def update
    if @appointment.update(appointment_params)
      redirect_to @appointment, notice: "Consulta atualizada."
    else
      @patients = current_user.patients.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @appointment.update!(status: :cancelled)
    redirect_to appointments_path, notice: "Consulta cancelada."
  end

  private

  def set_appointment
    @appointment = Appointment.find(params[:id])
    authorize @appointment
  end

  def appointment_params
    params.require(:appointment).permit(
      :patient_id, :scheduled_at, :duration_minutes,
      :status, :consultation_type, :notes_preview
    )
  end
end
