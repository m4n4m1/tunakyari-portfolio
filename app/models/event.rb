class Event < ApplicationRecord
scope :within_one_week, -> { where(time: Time.current..1.week.from_now).order(time: :asc) }
end

<<<<<<< HEAD
=======
  # フロントエンドが必要とする形式にデータを変換するメソッド
  # 実際には、このロジックをViewHelperやPresenterで扱う方が良い場合もあります。
  
end
>>>>>>> origin/main
