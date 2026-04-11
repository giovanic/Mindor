class MercadopagoWebhooksController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token
  skip_after_action :verify_authorized
  skip_after_action :verify_policy_scoped

  def create
    unless valid_signature?
      head :unauthorized
      return
    end

    if params[:type] == "payment"
      ProcessPaymentWebhookJob.perform_later(params[:data][:id].to_s)
    end

    head :ok
  end

  private

  def valid_signature?
    secret = Rails.application.credentials.dig(:mercadopago, :webhook_secret)
    return true if secret.blank? # Allow in development without secret configured

    manifest = "id:#{params.dig(:data, :id)};request-id:#{request.headers["x-request-id"]};ts:#{params[:date_created]};"
    expected = OpenSSL::HMAC.hexdigest("SHA256", secret, manifest)
    received = request.headers["x-signature"]&.split(",")&.find { |p| p.start_with?("v1=") }&.delete_prefix("v1=")

    received.present? && ActiveSupport::SecurityUtils.secure_compare(expected, received)
  end
end
