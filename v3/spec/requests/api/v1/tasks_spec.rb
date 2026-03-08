require "rails_helper"

RSpec.describe "Api::V1::Tasks", type: :request do
  let(:user)    { create(:user) }
  let(:headers) { { "X-User-Id" => user.id } }

  describe "without X-User-Id header" do
    it "returns 401" do
      get "/api/v1/tasks"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/tasks" do
    it "returns the current user's tasks" do
      create_list(:task, 3, user: user)
      get "/api/v1/tasks", headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(3)
    end

    it "filters by status" do
      create(:task, user: user, status: :done)
      create(:task, user: user, status: :pending)
      get "/api/v1/tasks", params: { status: "done" }, headers: headers
      expect(JSON.parse(response.body).all? { |t| t["status"] == "done" }).to be true
    end
  end

  describe "GET /api/v1/tasks/:id" do
    it "returns a task" do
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

  describe "POST /api/v1/tasks" do
    it "creates a task" do
      post "/api/v1/tasks",
           params: { task: { title: "New task", status: "pending" } },
           headers: headers
      expect(response).to have_http_status(:created)
    end

    it "returns 422 when title is missing" do
      post "/api/v1/tasks", params: { task: { description: "oops" } }, headers: headers
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 422 when due_date is in the past" do
      post "/api/v1/tasks",
           params: { task: { title: "Late task", due_date: 1.day.ago } },
           headers: headers
      expect(response).to have_http_status(:unprocessable_entity)
    end
    # no test for invalid status value — that still causes a 500 (ArgumentError not rescued)
  end

  describe "PATCH /api/v1/tasks/:id" do
    it "updates a task" do
      task = create(:task, user: user)
      patch "/api/v1/tasks/#{task.id}",
            params: { task: { status: "done" } },
            headers: headers
      expect(response).to have_http_status(:ok)
    end
  end

  describe "DELETE /api/v1/tasks/:id" do
    it "deletes a task" do
      task = create(:task, user: user)
      delete "/api/v1/tasks/#{task.id}", headers: headers
      expect(response).to have_http_status(:no_content)
    end
  end
end
