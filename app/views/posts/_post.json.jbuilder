json.extract! post, :id, :title, :body, :company_name, :user_id, :likes_count, :created_at, :updated_at
json.url post_url(post, format: :json)
