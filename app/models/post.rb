class Post < ApplicationRecord
    scope :created_within_24_hours, -> {
  where(created_at: 24.hours.ago..Time.current)
    .order(created_at: :desc)
}
end
