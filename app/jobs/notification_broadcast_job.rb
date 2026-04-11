class NotificationBroadcastJob < ApplicationJob
  queue_as :default

  def perform(user_id:, title:, body:, url: nil, notification_type: "system")
    notification = Notification.create!(
      user_id: user_id,
      title: title,
      body: body,
      url: url,
      notification_type: notification_type
    )

    ActionCable.server.broadcast(
      "notifications_#{user_id}",
      {
        id: notification.id,
        title: notification.title,
        body: notification.body,
        url: notification.url,
        created_at: notification.created_at.iso8601
      }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "notifications_#{user_id}",
      target: "notifications_badge",
      partial: "notifications/badge",
      locals: { count: Notification.where(user_id: user_id).unread.count }
    )
  end
end
