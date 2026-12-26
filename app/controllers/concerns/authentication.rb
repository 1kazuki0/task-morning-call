# ログインの仕組みをまとめたモジュール。ApplicationController で include して、全コントローラーで使う
module Authentication
  extend ActiveSupport::Concern

  # ApplicationControllerでinclude Authentication すると、
  # included do内の設定がApplicationControllerに登録される
  # （require_authentication自体は、ページへのリクエストのたびに実行される）
  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  # この中に書いたメソッドは、includeしたクラスの「クラスメソッド」になる。
  # なので各コントローラーでallow_unauthenticated_accessメソッドを呼べる。
  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    # ログインしているか。している：Session（真として扱われる）/ していない：nil（偽）
    def authenticated?
      resume_session
    end

    # before_actionで毎回呼ばれる。ログインしていなければ、ログイン画面へ追い返す
    def require_authentication
      resume_session || request_authentication
    end

    # cookieからログイン中のSessionを探して、Current.sessionに入れる
    # 同じリクエストで2回目以降に呼ばれたときは、DBを探さずに入れておいた値を使う
    def resume_session
      Current.session ||= find_session_by_cookie
    end

    # cookieのsession_id（署名付きなので書き換えられていない）で、sessionsテーブルから探す
    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    # ログインしていない人を追い返す。ログイン後に元のページへ戻れるよう、開こうとしたURLをGET のときだけsessionにメモしておく(リダイレクトで戻れるのは GET だけなので）(HEADも同じ扱い)
    # ログイン画面にリダイレクトする
    def request_authentication
      session[:return_to_after_authenticating] = request.url if request.get? || request.head?
      redirect_to new_session_path
    end

    # ログイン後の行き先。request_authenticationでメモしたURLがあればそこへ、なければダッシュボードページへ
    # session.deleteはメモを取り出すのと同時に消す（次のログインで古いメモを使わないように）
    def after_authentication_url
      session.delete(:return_to_after_authenticating) || dashboard_url
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end
end
