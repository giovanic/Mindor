class PaymentPolicy < ApplicationPolicy
  def show?   = record.appointment.user_id == user.id
  def create? = record.appointment.user_id == user.id
end
