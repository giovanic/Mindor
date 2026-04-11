class NotificationsController < ApplicationController
  def index
    skip_authorization
    skip_policy_scope
    @notifications = current_user.notifications.recent
  end

  def update
    @notification = current_user.notifications.find(params[:id])
    authorize @notification
    @notification.mark_as_read!
    head :ok
  end

  def destroy
    @notification = current_user.notifications.find(params[:id])
    authorize @notification
    @notification.destroy
    redirect_to notifications_path, notice: "Notificação removida."
  end

  def mark_all_read
    skip_authorization
    current_user.notifications.unread.update_all(read_at: Time.current)
    redirect_back_or_to notifications_path
  end
end
