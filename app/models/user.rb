class User < ApplicationRecord
  # ユーザーが作成したイベント
  has_many :events, dependent: :restrict_with_error

  # ユーザーが興味を登録したイベント
  has_many :interests, dependent: :destroy
  has_many :interested_events, through: :interests, source: :event

  has_many :post_likes, dependent: :destroy
  has_many :liked_posts, through: :post_likes, source: :post

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable
end
