class NewsController < ApplicationController
  def index
    @news = News.published.includes(:pole)
  end

  def show
    @article = News.published.find_by!(slug: params[:id])
  end
end
