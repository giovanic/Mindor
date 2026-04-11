class PatientsController < ApplicationController
  before_action :set_patient, only: %i[show edit update destroy export]

  def index
    authorize Patient
    @q = policy_scope(Patient).ransack(params[:q])
    @q.sorts = "name asc" if @q.sorts.empty?
    @pagy, @patients = pagy(:offset, @q.result.includes(:appointments), limit: 20)
  end

  def show
    @appointments = @patient.appointments.order(scheduled_at: :desc).limit(10)
    @emergency_contacts = @patient.emergency_contacts
  end

  def new
    @patient = current_user.patients.build
    authorize @patient
  end

  def create
    @patient = current_user.patients.build(patient_params)
    @patient.lgpd_consent_at = Time.current
    @patient.lgpd_consent_ip = request.remote_ip
    authorize @patient

    if @patient.save
      redirect_to @patient, notice: "Paciente cadastrado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @patient.update(patient_params)
      redirect_to @patient, notice: "Dados atualizados com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @patient.destroy
    redirect_to patients_path, notice: "Paciente removido."
  end

  def export
    data = {
      patient: @patient.as_json(except: %i[cpf_ciphertext medical_history_ciphertext]),
      cpf: @patient.cpf,
      medical_history: @patient.medical_history,
      emergency_contacts: @patient.emergency_contacts.as_json,
      appointments: @patient.appointments.as_json(only: %i[scheduled_at status consultation_type duration_minutes notes_preview])
    }
    render json: data
  end

  private

  def set_patient
    @patient = Patient.find(params[:id])
    authorize @patient
  end

  def patient_params
    params.require(:patient).permit(
      :name, :date_of_birth, :gender, :cpf, :phone, :email,
      :blood_type, :allergies, :medical_history, :avatar
    )
  end
end
