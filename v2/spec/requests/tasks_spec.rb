require "rails_helper"

RSpec.describe "Tasks", type: :request do
  describe "GET /tasks" do
    it "returns all tasks" do
      FactoryBot.create_list(:task, 3)
      get "/tasks"
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(3)
    end
  end

  describe "GET /tasks/:id" do
    it "returns a task" do
      task = FactoryBot.create(:task)
      get "/tasks/#{task.id}"
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["id"]).to eq(task.id)
    end
  end

  describe "POST /tasks" do
    it "creates a task" do
      user = FactoryBot.create(:user)
      post "/tasks", params: { task: { title: "New task", status: "pending", user_id: user.id } }
      expect(response).to have_http_status(:created)
    end

    it "returns 422 when title is missing" do
      user = FactoryBot.create(:user)
      post "/tasks", params: { task: { status: "pending", user_id: user.id } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /tasks/:id" do
    it "updates a task" do
      task = FactoryBot.create(:task)
      patch "/tasks/#{task.id}", params: { task: { status: "done" } }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["status"]).to eq("done")
    end
  end

  describe "DELETE /tasks/:id" do
    it "deletes a task" do
      task = FactoryBot.create(:task)
      delete "/tasks/#{task.id}"
      expect(response).to have_http_status(:no_content)
    end
  end
end
