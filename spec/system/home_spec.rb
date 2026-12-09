require 'rails_helper'

RSpec.describe "トップページ", type: :system do
  before do
    driven_by :rack_test
    visit root_path
  end

  it "タイトル名が表示される" do
    expect(page).to have_content("Task Morning Call")
  end

  it "メニューバーのタスク一覧が表示される" do
    expect(page).to have_content("タスク一覧")
  end

  it "ログインが表示される" do
    expect(page).to have_content("ログイン")
  end
end
