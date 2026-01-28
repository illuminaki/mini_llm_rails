class Message < ApplicationRecord
  validates :content, presence: true, length: { maximum: 10_000 }
  validates :role, presence: true, inclusion: { in: %w[user assistant] }
end
