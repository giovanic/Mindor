class AvailabilityPolicy < ApplicationPolicy
  def index?   = true
  def create?  = true
  def update?  = record.user_id == user.id
  def destroy? = record.user_id == user.id

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.where(user: user)
  end
end
