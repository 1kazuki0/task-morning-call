require 'rails_helper'

RSpec.describe "ログイン画面", type: :system do
  let(:user) { create(:user) }

  before do
    driven_by :rack_test
    visit new_session_path
  end

  describe "ログインする" do
    # 入力するパスワード。contextごとに中身を変える
    let(:password) { user.password }

    before do
      fill_in "email_address", with: user.email_address
      fill_in "password", with: password
      click_button "Sign in"
    end

    context "正しいパスワードの場合" do
      it "ダッシュボードに遷移する" do
        expect(page).to have_current_path(dashboard_path)
      end

      it "メニューバーのタスク一覧が表示される" do
        expect(page).to have_content("タスク一覧")
      end

      it "メニューバーのログアウトが表示される" do
        expect(page).to have_content("ログアウト")
      end

      it "新規登録が表示されない" do
        expect(page).to have_no_link("新規登録")
      end

      it "ログインが表示されない" do
        expect(page).to have_no_link("ログイン")
      end
    end

    context "間違ったパスワードの場合" do
      let(:password) { "not_password" }

      it "ログイン画面のまま" do
        expect(page).to have_current_path(new_session_path)
      end

      it "ログアウトが表示されない" do
        expect(page).to have_no_link("ログアウト")
      end
    end
  end
end
