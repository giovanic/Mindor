class SessionRecordingPolicy < ApplicationPolicy
  def create?  = record.consultation_record.appointment.user_id == user.id
  def destroy? = record.consultation_record.appointment.user_id == user.id
end
