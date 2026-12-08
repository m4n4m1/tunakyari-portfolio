class Post < ApplicationRecord
  belongs_to :user, optional: true
  has_many :post_likes, dependent: :destroy
  has_many :liked_by_users, through: :post_likes, source: :user

    scope :created_within_24_hours, -> {
  where(created_at: 24.hours.ago..Time.current)
    .order(created_at: :desc)
}
end
