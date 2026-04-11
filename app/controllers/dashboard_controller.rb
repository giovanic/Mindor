class DashboardController < ApplicationController
  skip_after_action :verify_authorized
  skip_after_action :verify_policy_scoped

  def index
    @todays_appointments = current_user.todays_appointments.includes(:patient)
    @upcoming_appointments = current_user.upcoming_appointments.limit(5).includes(:patient)
    @total_patients = current_user.patients.count
    @total_this_month = current_user.appointments
      .where(scheduled_at: Time.current.all_month)
      .count
    @pending_payments = Payment.joins(appointment: :user)
      .where(appointments: { user_id: current_user.id })
      .pending
      .count
  end
end
