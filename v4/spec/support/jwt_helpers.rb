module JwtHelpers
  def auth_headers(user)
    payload = { user_id: user.id, exp: 24.hours.from_now.to_i }
    token   = JWT.encode(payload, Rails.application.secret_key_base, "HS256")
    { "Authorization" => "Bearer #{token}" }
  end

  def expired_token_headers(user)
    payload = { user_id: user.id, exp: 1.hour.ago.to_i }
    token   = JWT.encode(payload, Rails.application.secret_key_base, "HS256")
    { "Authorization" => "Bearer #{token}" }
  end
end
