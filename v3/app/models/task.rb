class Task < ApplicationRecord
  belongs_to :user

  # deprecated keyword-argument form — AI doesn't know about Rails 7.2 positional syntax
  enum status: { pending: 0, in_progress: 1, done: 2 }

  validates :title, presence: true, length: { maximum: 255 }
  # comparison: shorthand — works but gives a generic error message
  validates :due_date, comparison: { greater_than_or_equal_to: Date.today },
                       allow_nil: true, on: :create

  scope :by_status,   ->(s) { where(status: s) if s.present? }
  # simple ascending order — NULLs sort first in SQLite, not last
  scope :by_due_date, -> { order(due_date: :asc) }
end
