require "test_helper"

class NextEngineAccountTest < ActiveSupport::TestCase
  test "stores access and refresh tokens encrypted in the database" do
    account = NextEngineAccount.upsert_tokens!(
      company_ne_id: "company-001",
      uid: "uid-001",
      access_token: "access-token-plain",
      refresh_token: "refresh-token-plain",
      pic_ne_id: "pic-001",
      company_name: "Example Company",
      pic_name: "Taro Morita",
      pic_kana: "モリタタロウ",
      pic_mail_address: "taro@example.com"
    )

    raw_access_token = NextEngineAccount.connection.select_value(
      "SELECT access_token FROM next_engine_accounts WHERE id = #{account.id}"
    )
    raw_refresh_token = NextEngineAccount.connection.select_value(
      "SELECT refresh_token FROM next_engine_accounts WHERE id = #{account.id}"
    )

    assert_equal "access-token-plain", account.access_token
    assert_equal "refresh-token-plain", account.refresh_token
    assert_not_includes raw_access_token, "access-token-plain"
    assert_not_includes raw_refresh_token, "refresh-token-plain"
  end
end
