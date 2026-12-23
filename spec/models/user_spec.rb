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
  # バリデーション
  # ==================================================
  describe "メールアドレスのバリデーション" do
    context "同じメールアドレスが登録されている場合" do
      let(:other_user) { build(:user, email_address: user.email_address) }

      before do
        user.save!
        other_user.valid?
      end

      it "登録することができない" do
        expect(other_user).to be_invalid
      end

      it "ログインをうながすエラーメッセージが入る" do
        expect(other_user.errors.full_messages_for(:email_address)).to include("メールアドレスはすでに登録されています。ログインしてください。")
      end
    end

    context "メールアドレスが空の場合" do
      let(:user) { build(:user, email_address: "") }

      it "登録することができない" do
        expect(user).to be_invalid
      end

      it "入力必須のエラーメッセージが入る" do
        user.valid?
        expect(user.errors.full_messages_for(:email_address)).to include("メールアドレスを入力してください")
      end
    end

    context "メールアドレスの形式が正しくない場合" do
      let(:user) { build(:user, email_address: "user@.example.com") }

      it "登録することができない" do
        expect(user).to be_invalid
      end

      it "不正な値のエラーメッセージが入る" do
        user.valid?
        expect(user.errors.full_messages_for(:email_address)).to include("メールアドレスは不正な値です")
      end
    end

    context "メールアドレスの大文字・小文字だけが違う場合" do
      let(:other_user) { build(:user, email_address: user.email_address.upcase) }

      before do
        user.save!
      end

      it "登録することができない" do
        expect(other_user).to be_invalid
      end
    end
  end

  describe "パスワードのバリデーション" do
    context "長さが9文字の場合" do
      let(:user) { build(:user, password: "Sample#12") }

      it "登録することができない" do
        expect(user).to be_invalid
      end

      it "文字数制限のエラーメッセージが入る" do
        user.valid?
        expect(user.errors.full_messages_for(:password)).to include("パスワードは10文字以上にしてください")
      end
    end

    context "長さが10文字の場合" do
      let(:user) { build(:user, password: "Sample#123") }

      it "正常に登録できる" do
        expect(user).to be_valid
      end
    end

    context "英大文字が含まれていない場合" do
      let(:user) { build(:user, password: "password#123") }

      it "登録することができない" do
        expect(user).to be_invalid
      end

      it "使う文字の種類のエラーメッセージが入る" do
        user.valid?
        expect(user.errors.full_messages_for(:password)).to include("パスワードは半角の英大文字・英小文字・数字・記号を1文字以上含めてください")
      end
    end

    context "英小文字が含まれていない場合" do
      let(:user) { build(:user, password: "PASSWORD#123") }

      it "登録することができない" do
        expect(user).to be_invalid
      end
    end

    context "数字が含まれていない場合" do
      let(:user) { build(:user, password: "Password#abc") }

      it "登録することができない" do
        expect(user).to be_invalid
      end
    end

    context "記号が含まれていない場合" do
      let(:user) { build(:user, password: "Password1234") }

      it "登録することができない" do
        expect(user).to be_invalid
      end
    end

    context "空白が含まれている場合" do
      let(:user) { build(:user, password: " Password#123") }

      it "登録することができない" do
        expect(user).to be_invalid
      end

      it "空白禁止のエラーメッセージが入る" do
        user.valid?
        expect(user.errors.full_messages_for(:password)).to include("パスワードには半角の英字・数字・記号以外の文字（空白や全角文字など）は使えません")
      end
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
