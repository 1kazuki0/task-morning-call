require 'rails_helper'

RSpec.describe User, type: :model do
  # factory_botを参照
  let(:user) { build(:user) }

  # ==================================================
  # 正常値
  # ==================================================
  describe "ユーザー登録" do
    it "正しく登録される" do
      user.save
      expect(user).to be_persisted
    end
  end

  # ==================================================
  # 正規化
  # ==================================================
  describe "メールアドレスの正規化" do
    context "大文字が含まれている場合" do
      # この context の中だけ、user を大文字入りのメールアドレスで作る
      let(:user) { create(:user, email_address: "User@Example.COM") }

      it "小文字に変換して登録される" do
        expect(user.email_address).to eq("user@example.com")
      end
    end

    context "前後に空白が含まれている場合" do
      let(:user) { create(:user, email_address: "  user@example.com  ") }

      it "空白が削除され登録される" do
        expect(user.email_address).to eq("user@example.com")
      end
    end

    # 正規化は保存するときだけでなく、探すときにも効く（ログインで大文字・小文字を区別しないのはこのため）
    context "大文字と空白が入ったメールアドレスで探す場合" do
      let!(:user) { create(:user, email_address: "user@example.com") }

      it "登録したユーザーが見つかる" do
        expect(described_class.find_by(email_address: "  USER@example.com ")).to eq(user)
      end
    end
  end
end
