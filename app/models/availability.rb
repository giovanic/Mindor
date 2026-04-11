class Availability < ApplicationRecord
  belongs_to :user

  DAYS = %w[Domingo Segunda Terça Quarta Quinta Sexta Sábado].freeze

  validates :day_of_week, inclusion: { in: 0..6 }, uniqueness: { scope: :user_id }
  validates :start_time, presence: true
  validates :end_time, presence: true
  validate :end_time_after_start_time

  def day_name
    DAYS[day_of_week]
  end

  private

  def end_time_after_start_time
    return unless start_time && end_time
    errors.add(:end_time, :before_start_time) if end_time <= start_time
  end
end
