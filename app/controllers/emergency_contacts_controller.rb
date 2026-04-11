class EmergencyContactsController < ApplicationController
  before_action :set_patient
  before_action :set_contact, only: %i[destroy]

  def new
    @emergency_contact = @patient.emergency_contacts.build
    authorize @emergency_contact, policy_class: EmergencyContactPolicy
  end

  def create
    @emergency_contact = @patient.emergency_contacts.build(contact_params)
    authorize @emergency_contact, policy_class: EmergencyContactPolicy

    if @emergency_contact.save
      redirect_to @patient, notice: "Contato de emergência adicionado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @emergency_contact.destroy
    redirect_to @patient, notice: "Contato removido."
  end

  private

  def set_patient
    @patient = current_user.patients.find(params[:patient_id])
  end

  def set_contact
    @emergency_contact = @patient.emergency_contacts.find(params[:id])
    authorize @emergency_contact, policy_class: EmergencyContactPolicy
  end

  def contact_params
    params.require(:emergency_contact).permit(:name, :phone, :relationship)
  end
end
