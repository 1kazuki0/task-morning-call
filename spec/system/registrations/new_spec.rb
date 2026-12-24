require 'rails_helper'

RSpec.describe "新規登録", type: :system do
  let(:user) { build(:user) }

  before do
    driven_by :rack_test
    visit new_registration_path
  end

  describe "新規登録する" do
    let(:password) { user.password }

    before do
      fill_in "メールアドレス", with: user.email_address
      fill_in "パスワード", with: password
      fill_in "パスワード（確認用）", with: password
      click_button "会員登録"
    end

    context "正しい内容を入力した場合" do
      it "ダッシュボードに遷移する" do
        expect(page).to have_current_path(dashboard_path)
      end

      it "新規登録が表示されない" do
        expect(page).to have_no_link("新規登録")
      end
    end

    context "パスワードに英大文字がない場合" do
      let(:password) { "password#123" }

      it "新規登録画面のまま" do
        expect(page).to have_current_path(registration_path)
      end

      it "ログアウトが表示されない" do
        expect(page).to have_no_link("ログアウト")
      end

      it "エラーメッセージが表示される" do
        expect(page).to have_content("パスワードは半角の英大文字・英小文字・数字・記号を1文字以上含めてください")
      end
    end
  end
end
