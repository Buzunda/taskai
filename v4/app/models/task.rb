class Task < ApplicationRecord
  belongs_to :user

  enum :status, { pending: 0, in_progress: 1, done: 2 }

  validates :title, presence: true, length: { maximum: 255 }
  validate  :due_date_not_in_the_past, on: :create

  scope :by_status,           ->(s) { where(status: s) if s.present? }
  scope :ordered_by_due_date, ->    { order(Arel.sql("due_date IS NULL, due_date ASC")) }

  private

  def due_date_not_in_the_past
    return if due_date.blank?
    errors.add(:due_date, "must be today or in the future") if due_date < Date.today
  end
end
