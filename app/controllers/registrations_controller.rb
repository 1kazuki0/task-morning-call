class RegistrationsController < ApplicationController
  # 認証確認をスキップ
  allow_unauthenticated_access only: %i[new create]
  # 制限回数10回、3分以内、createアクションのみ、制限時に新規登録画面へリダイレクト
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_registration_path, alert: t("registrations.rate_limited") }

  def new
    Rails.logger.info "ユーザー新規登録画面 表示処理 開始"
    @user = User.new
    Rails.logger.info "ユーザー新規登録画面 表示処理 成功"
  end

  def create
    Rails.logger.info "ユーザー新規登録画面 登録処理 開始"
    @user = User.new(registration_params)
    if @user.save
      start_new_session_for @user
      redirect_to after_authentication_url
      Rails.logger.info "ユーザー新規登録画面 登録処理 成功"
    else
      render :new, status: :unprocessable_content
      Rails.logger.info "ユーザー新規登録画面 登録処理 失敗"
    end
    Rails.logger.info "ユーザー新規登録画面 登録処理 終了"
  end

  private

  def registration_params
    params.expect(user: [ :email_address, :password, :password_confirmation ])
  end
end
