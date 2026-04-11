class PatientPolicy < ApplicationPolicy
  def index?   = true
  def show?    = own_patient?
  def create?  = true
  def update?  = own_patient?
  def destroy? = own_patient?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.where(user: user)
  end

  private

  def own_patient? = record.user_id == user.id
end
