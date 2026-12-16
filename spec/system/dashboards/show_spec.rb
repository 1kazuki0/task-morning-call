require 'rails_helper'

RSpec.describe "ダッシュボード", type: :system do
  let(:user) { create(:user) }

  before do
    driven_by :rack_test
  end

  context "ログインしている場合" do
    before do
      visit new_session_path
      fill_in "email_address", with: user.email_address
      fill_in "password", with: user.password
      click_button "Sign in"
    end

    describe "ダッシュボードを開く" do
      before do
        visit dashboard_path
      end

      it "ダッシュボードが表示される" do
        expect(page).to have_current_path(dashboard_path)
      end
    end

    # ログアウトボタンはヘッダーでどこでも表示可能のため、代表してダッシュボードに記載
    describe "ログアウトボタンを押す" do
      before do
        click_link "ログアウト"
      end

      it "トップページに戻る" do
        expect(page).to have_current_path(root_path)
      end

      it "ログアウトが表示されない" do
        expect(page).to have_no_link("ログアウト")
      end

      it "ダッシュボードを開くとログイン画面に遷移する" do
        visit dashboard_path
        expect(page).to have_current_path(new_session_path)
      end
    end
  end

  context "ログインしていない場合" do
    describe "ダッシュボードを開く" do
      before do
        visit dashboard_path
      end

      it "ログイン画面に遷移する" do
        expect(page).to have_current_path(new_session_path)
      end
    end
  end
end
