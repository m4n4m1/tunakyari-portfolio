class HomeController < ApplicationController
  def home
    @events = Event.order(time: :asc)  # 日付順に並べたい場合
    @posts = Post.order(created_at: :asc)
  end
end