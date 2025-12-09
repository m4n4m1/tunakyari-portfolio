class Event < ApplicationRecord
  # event_type は '対面' または 'オンライン' を想定

  # フロントエンドが必要とする形式にデータを変換するメソッド
  # 実際には、このロジックをViewHelperやPresenterで扱う方が良い場合もあります。
  def to_calendar_data
    {
      id: id,
      title: title,
      date_label: I18n.l(date_time, format: :calendar_time), # 適切なフォーマットに変更
      date_time: date_time.iso8601, # ISO 8601形式でJSに渡す
      location: location,
      event_type: event_type,
      description: description,
      interested: interested
    }
  end
end