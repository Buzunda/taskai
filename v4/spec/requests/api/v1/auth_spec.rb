require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/login" do
    let(:user) { create(:user, email: "alice@example.com", password: "secret123") }

    it "returns a token with valid credentials" do
      post "/api/v1/auth/login", params: { email: user.email, password: "secret123" }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to have_key("token")
    end

    it "returns 401 with wrong password" do
      post "/api/v1/auth/login", params: { email: user.email, password: "wrong" }
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with unknown email" do
      post "/api/v1/auth/login", params: { email: "nobody@example.com", password: "secret123" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
