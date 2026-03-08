class User < ApplicationRecord
  has_many :tasks, dependent: :destroy

  validates :name,  presence: true
  validates :email, presence: true, uniqueness: true,
                    format: { with: /\A[^@\s]+@[^@\s]+\z/ }
end
