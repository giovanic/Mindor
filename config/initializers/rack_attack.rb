# frozen_string_literal: true

ActiveSupport::Reloader.to_prepare do
  Rack::Attack.throttle("login/ip", limit: 10, period: 60) do |req|
    req.ip if req.path == "/users/sign_in" && req.post?
  end

  Rack::Attack.throttle("mercadopago/webhook", limit: 100, period: 60) do |req|
    req.ip if req.path == "/webhooks/mercadopago" && req.post?
  end

  Rack::Attack.throttle("api/ip", limit: 300, period: 300) do |req|
    req.ip
  end

  Rack::Attack.blocklisted_responder = lambda do |_env|
    [ 429, { "Content-Type" => "application/json" }, [ { error: "Rate limit exceeded" }.to_json ] ]
  end
end
