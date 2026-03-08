module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!

      def create
        user = User.find_by(email: params[:email].to_s.downcase)

        if user&.authenticate(params[:password])
          payload = {
            user_id: user.id,
            exp:     24.hours.from_now.to_i
          }
          token = JWT.encode(payload, Rails.application.secret_key_base, "HS256")
          render json: { token: token }, status: :ok
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end
    end
  end
end
