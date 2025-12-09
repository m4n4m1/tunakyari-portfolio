class Interest < ApplicationRecord
  belongs_to :user
  belongs_to :event
  # 1つのイベントに対して1人のユーザーが複数回興味登録できないようにする
  validates :user_id, uniqueness: { scope: :event_id }
end
