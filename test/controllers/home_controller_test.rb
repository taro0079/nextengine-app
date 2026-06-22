require "test_helper"
require "net/http"

class HomeControllerTest < ActionDispatch::IntegrationTest
  setup do
    @original_post_form = Net::HTTP.method(:post_form)
    ENV["NEXT_ENGINE_CLIENT_ID"] = "client-001"
    ENV["NEXT_ENGINE_CLIENT_SECRET"] = "secret-001"
  end

  teardown do
    Net::HTTP.define_singleton_method(:post_form, @original_post_form)
    ENV.delete("NEXT_ENGINE_CLIENT_ID")
    ENV.delete("NEXT_ENGINE_CLIENT_SECRET")
  end

  test "shows top page without authenticating" do
    get root_path

    assert_response :success
    assert_select "p", text: "Next Engine からの遷移時に uid と state を受け取って認証します。"
    assert_equal 0, NextEngineAccount.count
  end

  test "authenticates and stores tokens when uid and state are present" do
    response = Struct.new(:body).new(
      {
        "result" => "success",
        "access_token" => "access-token-plain",
        "refresh_token" => "refresh-token-plain",
        "company_ne_id" => "company-001",
        "company_name" => "Example Company",
        "company_kana" => "エグザンプル",
        "uid" => "uid-001",
        "pic_ne_id" => "pic-001",
        "pic_name" => "Taro Morita",
        "pic_kana" => "モリタタロウ",
        "pic_mail_address" => "taro@example.com"
      }.to_json
    )

    Net::HTTP.define_singleton_method(:post_form) do |_uri, _params|
      response
    end

    get root_path, params: { uid: "uid-001", state: "state-001" }

    assert_response :success
    assert_equal 1, NextEngineAccount.count
    assert_equal "company-001", NextEngineAccount.first.company_ne_id
    assert_select "p", text: "Next Engine の認証情報を保存しました。"
  end
end
