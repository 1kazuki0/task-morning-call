class User < ApplicationRecord
  # モデルに「パスワードを安全に保存して、ログイン時に照合する」機能をまとめて追加するメソッド
  has_secure_password

  # ==================================================
  # アソシエーション
  # ==================================================
  # 1ユーザーに対して多くのsessionsを持っている（別機種ログインに備えて）
  # ユーザーが削除されたら、その人のセッションも削除する
  has_many :sessions, dependent: :destroy

  # email_addressの値を、文字列先頭と末尾の空白文字を全て取り除き、大文字があれば小文字にする。
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # ==================================================
  # バリデーション
  # ==================================================

  validates :email_address, uniqueness: true,
                            presence: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP } # メールアドレスの形式を判定するための正規表現（HTMLの仕様書）

  # has_secure_password内に空のパスワードを弾く処理が入っているのでpresence不要
  validates :password, length: { minimum: 10, message: "は10文字以上にしてください" },
                       allow_nil: true
  validates :password, format: { with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!-\/:-@\[-`{-~]).*\z/,
                                 message: "は半角の英大文字・英小文字・数字・記号を1文字以上含めてください" },
                       allow_nil: true
  validates :password, format: { with: /\A[a-zA-Z\d!-\/:-@\[-`{-~]+\z/,
                                 message: "には半角の英字・数字・記号以外の文字（空白や全角文字など）は使えません" },
                       allow_nil: true
end
