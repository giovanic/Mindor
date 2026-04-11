class ConsultationRecordPolicy < ApplicationPolicy
  def show?    = own_record?
  def create?  = own_record?
  def update?  = own_record?
  def destroy? = own_record?

  private

  def own_record? = record.appointment.user_id == user.id
end
