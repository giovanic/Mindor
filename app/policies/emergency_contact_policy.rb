class EmergencyContactPolicy < ApplicationPolicy
  def new?    = record.patient.user_id == user.id
  def create? = new?
  def destroy? = new?
end
