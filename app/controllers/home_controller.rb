class HomeController < ApplicationController
  # 認証確認をスキップ
  allow_unauthenticated_access only: %i[index]
  def index
  end
end
