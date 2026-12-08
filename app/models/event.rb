class Event < ApplicationRecord
  # イベントを作成したユーザー
  belongs_to :user

  # このイベントに興味を登録したユーザー
  has_many :interests, dependent: :destroy
  has_many :interested_users, through: :interests, source: :user


  # 1週間以内に開催されるイベント
  scope :within_one_week, -> {
    where(time: Time.current..1.week.from_now)
      .order(time: :asc)
  }

  # イベント種別ごとの取得
  scope :user_events, -> {
    where(event_type: "user_event")
  }

  scope :admin_events, -> {
    where(event_type: "admin_event")
  }

  validates :title,
            presence: true,
            length: { maximum: 100 }

  validates :body,
            presence: true,
            length: { maximum: 2_000 }

  validates :time,
            presence: true

  validates :event_type,
            presence: true,
            inclusion: {
              in: %w[user_event admin_event]
            }

  validate :place_required_for_in_person_event

  # 一般ユーザーが作成したイベントか
  def user_event?
    event_type == "user_event"
  end

  # 管理者が作成した公式イベントか
  def admin_event?
    event_type == "admin_event"
  end

  private

  def place_required_for_in_person_event
    return if online?
    return if place.present?

    errors.add(:place, "を入力してください")
  end
end
