class HomeController < ApplicationController
  def index
    return unless next_engine_auth_params_present?

    @next_engine_account = NextEngine::AuthenticateAccount.call(
      uid: params[:uid],
      state: params[:state]
    )
    @authentication_notice = "Next Engine の認証情報を保存しました。"
  rescue NextEngine::AuthenticateAccount::Error => e
    @authentication_error = e.message
  end

  private

  def next_engine_auth_params_present?
    params[:uid].present? && params[:state].present?
  end
end
