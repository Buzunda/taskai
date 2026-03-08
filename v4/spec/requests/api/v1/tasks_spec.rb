require "rails_helper"

RSpec.describe "Api::V1::Tasks", type: :request do
  let(:user)    { create(:user) }
  let(:headers) { auth_headers(user) }

  # ─── Authentication ──────────────────────────────────────────────────────────

  describe "with no Authorization header" do
    it "returns 401" do
      get "/api/v1/tasks"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "with an expired token" do
    it "returns 401" do
      get "/api/v1/tasks", headers: expired_token_headers(user)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "with a malformed token" do
    it "returns 401" do
      get "/api/v1/tasks", headers: { "Authorization" => "Bearer notavalidtoken" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  # ─── GET /api/v1/tasks ───────────────────────────────────────────────────────

  describe "GET /api/v1/tasks" do
    it "returns only the current user's tasks" do
      create_list(:task, 3, user: user)
      create(:task)
      get "/api/v1/tasks", headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(3)
    end

    it "filters by status" do
      create(:task, user: user, status: :done)
      create(:task, user: user, status: :pending)
      get "/api/v1/tasks", params: { status: "done" }, headers: headers
      body = JSON.parse(response.body)
      expect(body.size).to eq(1)
      expect(body.first["status"]).to eq("done")
    end

    it "orders by due_date with nulls last" do
      create(:task, user: user, due_date: 5.days.from_now, title: "Far")
      create(:task, user: user, due_date: nil,             title: "Null")
      create(:task, user: user, due_date: 1.day.from_now,  title: "Near")
      get "/api/v1/tasks", headers: headers
      titles = JSON.parse(response.body).map { |t| t["title"] }
      expect(titles).to eq(["Near", "Far", "Null"])
    end
  end

  # ─── GET /api/v1/tasks/:id ───────────────────────────────────────────────────

  describe "GET /api/v1/tasks/:id" do
    it "returns the task" do
      task = create(:task, user: user)
      get "/api/v1/tasks/#{task.id}", headers: headers
      expect(response).to have_http_status(:ok)
    end

    it "returns 404 for another user's task" do
      other_task = create(:task)
      get "/api/v1/tasks/#{other_task.id}", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  # ─── POST /api/v1/tasks ──────────────────────────────────────────────────────

  describe "POST /api/v1/tasks" do
    it "creates a task and returns 201" do
      post "/api/v1/tasks",
           params: { task: { title: "New task", status: "pending", due_date: 3.days.from_now } },
           headers: headers
      expect(response).to have_http_status(:created)
    end

    it "returns 422 when title is missing" do
      post "/api/v1/tasks", params: { task: { description: "no title" } }, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns 422 when due_date is in the past" do
      post "/api/v1/tasks",
           params: { task: { title: "Late", due_date: 1.day.ago } },
           headers: headers
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns 422 for an invalid status value" do
      post "/api/v1/tasks",
           params: { task: { title: "Bad status", status: "flying" } },
           headers: headers
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  # ─── PATCH /api/v1/tasks/:id ─────────────────────────────────────────────────

  describe "PATCH /api/v1/tasks/:id" do
    it "updates the task" do
      task = create(:task, user: user, status: :pending)
      patch "/api/v1/tasks/#{task.id}",
            params: { task: { status: "done" } },
            headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["status"]).to eq("done")
    end

    it "returns 404 for another user's task" do
      other_task = create(:task)
      patch "/api/v1/tasks/#{other_task.id}",
            params: { task: { title: "hacked" } },
            headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  # ─── DELETE /api/v1/tasks/:id ────────────────────────────────────────────────

  describe "DELETE /api/v1/tasks/:id" do
    it "destroys the task and returns 204" do
      task = create(:task, user: user)
      expect {
        delete "/api/v1/tasks/#{task.id}", headers: headers
      }.to change(Task, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 for another user's task" do
      other_task = create(:task)
      delete "/api/v1/tasks/#{other_task.id}", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end
end
