class Appointment < ApplicationRecord
  belongs_to :user
  belongs_to :patient
  has_one :consultation_record, dependent: :destroy
  has_one :payment, dependent: :destroy

  has_paper_trail

  enum :status, {
    scheduled: 0,
    confirmed: 1,
    completed: 2,
    cancelled: 3,
    no_show: 4
  }

  enum :consultation_type, {
    in_person: 0,
    online: 1
  }

  scope :scheduled_or_confirmed, -> { where(status: [ :scheduled, :confirmed ]) }
  scope :upcoming, -> { where("scheduled_at >= ?", Time.current) }
  scope :past, -> { where("scheduled_at < ?", Time.current) }
  scope :for_user, ->(user) { where(user: user) }

  validates :scheduled_at, presence: true
  validates :duration_minutes, numericality: { greater_than: 0 }
  validate :no_scheduling_conflicts, on: :create

  after_create_commit :notify_scheduled
  after_update_commit :notify_status_change, if: :saved_change_to_status?

  def end_time
    scheduled_at + duration_minutes.minutes
  end

  def paid?
    payment&.paid?
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[scheduled_at status consultation_type created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[patient]
  end

  private

  def no_scheduling_conflicts
    return unless user && scheduled_at

    conflict = user.appointments
      .scheduled_or_confirmed
      .where.not(id: id)
      .where("scheduled_at < ? AND (scheduled_at + (duration_minutes * interval '1 minute')) > ?",
             end_time, scheduled_at)
      .exists?

    errors.add(:scheduled_at, :conflict) if conflict
  end

  def notify_scheduled
    NotificationBroadcastJob.perform_later(
      user_id: user_id,
      title: "Nova consulta agendada",
      body: "#{patient.name} — #{scheduled_at.strftime('%d/%m/%Y às %H:%M')}",
      url: Rails.application.routes.url_helpers.appointment_path(self)
    )
  end

  def notify_status_change
    return if cancelled? || completed?
    NotificationBroadcastJob.perform_later(
      user_id: user_id,
      title: "Consulta #{I18n.t("activerecord.attributes.appointment.statuses.#{status}")}",
      body: "#{patient.name} — #{scheduled_at.strftime('%d/%m/%Y às %H:%M')}",
      url: Rails.application.routes.url_helpers.appointment_path(self)
    )
  end
end
