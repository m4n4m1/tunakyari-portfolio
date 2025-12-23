class HomeController < ApplicationController
  def home
    @events = Event.within_one_week  
    @posts = Post.created_within_24_hours
  end
end