class ProcessPaymentWebhookJob < ApplicationJob
  queue_as :default

  def perform(mp_payment_id)
    sdk = MercadoPago::SDK.new(Rails.application.credentials.dig(:mercadopago, :access_token))
    result = sdk.payment.get(mp_payment_id)
    return unless result[:status] == 200

    mp_data = result[:response]
    appointment_id = mp_data["external_reference"]&.delete_prefix("appointment_")
    return unless appointment_id

    payment = Payment.find_by!(
      appointment_id: appointment_id.to_i
    )

    new_status = case mp_data["status"]
    when "approved"           then :approved
    when "in_process"         then :in_process
    when "rejected"           then :rejected
    when "refunded"           then :refunded
    when "cancelled"          then :cancelled
    else                           :pending
    end

    payment.update!(
      mercadopago_payment_id: mp_payment_id,
      status: new_status,
      paid_at: (Time.current if new_status == :approved)
    )

    if payment.approved?
      NotificationBroadcastJob.perform_later(
        user_id: payment.appointment.user_id,
        title: "Pagamento recebido",
        body: "#{payment.appointment.patient.name} — R$ #{payment.amount}",
        url: Rails.application.routes.url_helpers.appointment_path(payment.appointment)
      )
    end
  end
end
