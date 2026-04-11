class PaymentsController < ApplicationController
  before_action :set_appointment

  def show
    @payment = @appointment.payment
    authorize @payment
  end

  def create
    @payment = @appointment.build_payment(
      amount: @appointment.user.consultation_value || 0,
      currency: "BRL",
      status: :pending
    )
    authorize @payment

    sdk = Mercadopago::SDK.new(Rails.application.credentials.dig(:mercadopago, :access_token))

    preference_data = {
      items: [
        {
          title: "Consulta — #{@appointment.patient.name}",
          quantity: 1,
          unit_price: @payment.amount.to_f,
          currency_id: "BRL"
        }
      ],
      back_urls: {
        success: appointment_payment_url(@appointment),
        failure: appointment_payment_url(@appointment),
        pending: appointment_payment_url(@appointment)
      },
      auto_return: "approved",
      notification_url: mercadopago_webhook_url,
      external_reference: "appointment_#{@appointment.id}"
    }

    result = sdk.preference.create(preference_data)

    if result[:status] == 201
      @payment.update!(mercadopago_preference_id: result[:response]["id"])
      @payment.save!
      redirect_to result[:response]["init_point"], allow_other_host: true
    else
      redirect_to appointment_path(@appointment), alert: "Não foi possível gerar a cobrança. Tente novamente."
    end
  end

  private

  def set_appointment
    @appointment = current_user.appointments.find(params[:appointment_id])
  end
end
