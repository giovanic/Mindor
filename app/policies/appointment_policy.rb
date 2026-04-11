class AppointmentPolicy < ApplicationPolicy
  def index?   = true
  def show?    = own_appointment?
  def create?  = true
  def update?  = own_appointment?
  def destroy? = own_appointment?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.where(user: user)
  end

  private

  def own_appointment? = record.user_id == user.id
end
