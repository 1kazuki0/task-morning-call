require 'rails_helper'

RSpec.describe "トップページ", type: :system do
  before do
    driven_by :rack_test
    visit root_path
  end

  it "タイトル名が表示される" do
    expect(page).to have_content(SITE_NAME)
  end

  it "新規登録が表示される" do
    expect(page).to have_content("新規登録")
  end

  it "ログインが表示される" do
    expect(page).to have_content("ログイン")
  end

  it "メニューバーのタスク一覧が表示されない" do
    expect(page).to have_no_content("タスク一覧")
  end
end
