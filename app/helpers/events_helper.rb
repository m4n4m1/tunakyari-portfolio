module EventsHelper
  # 指定した start_date（その月の1日）から月カレンダーの行配列を返す
  # 返り値: [[Date, Date, ...], [...], ...]（各行は 7 要素）
  def month_calendar_matrix(start_of_month)
    first = start_of_month.beginning_of_month
    last  = start_of_month.end_of_month

    # カレンダーの先頭は週の開始日（ここでは月曜）
    start_date = first.beginning_of_week(:monday)
    end_date   = last.end_of_week(:monday)

    matrix = []
    current = start_date
    while current <= end_date
      week = (0..6).map { |i| current + i.days }
      matrix << week
      current += 7.days
    end
    matrix
  end
end
