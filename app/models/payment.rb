class Payment < ApplicationRecord
  belongs_to :appointment

  has_paper_trail

  enum :status, {
    pending: 0,
    approved: 1,
    in_process: 2,
    rejected: 3,
    refunded: 4,
    cancelled: 5
  }

  validates :amount, numericality: { greater_than: 0 }
  validates :currency, presence: true

  def paid?
    approved?
  end

  def status_label
    I18n.t("payment.statuses.#{status}")
  end
end
