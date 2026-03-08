class Task < ApplicationRecord
  belongs_to :user

  validates :title,  presence: true
  validates :status, inclusion: { in: %w[pending in_progress done] }, allow_nil: true
end
