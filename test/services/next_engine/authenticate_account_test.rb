require "test_helper"

class NextEngine::AuthenticateAccountTest < ActiveSupport::TestCase
  test "requests tokens and stores them in next_engine_accounts" do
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

    account = NextEngine::AuthenticateAccount.call(
      uid: "uid-001",
      state: "state-001",
      client_id: "client-001",
      client_secret: "secret-001",
      post_form: ->(_uri, _params) { response }
    )

    assert_equal "company-001", account.company_ne_id
    assert_equal "uid-001", account.uid
    assert_equal "access-token-plain", account.access_token
    assert_equal "refresh-token-plain", account.refresh_token
  end

  test "raises when the response is not successful" do
    response = Struct.new(:body).new({ "result" => "error", "message" => "invalid" }.to_json)

    error = assert_raises(NextEngine::AuthenticateAccount::ResponseError) do
      NextEngine::AuthenticateAccount.call(
        uid: "uid-001",
        state: "state-001",
        client_id: "client-001",
        client_secret: "secret-001",
        post_form: ->(_uri, _params) { response }
      )
    end

    assert_equal "invalid", error.message
  end
end
