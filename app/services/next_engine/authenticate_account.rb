require "json"
require "net/http"

module NextEngine
  class AuthenticateAccount
    AUTH_URI = URI("https://api.next-engine.org/api_neauth")

    class Error < StandardError; end
    class ConfigurationError < Error; end
    class ResponseError < Error; end

    def self.call(**kwargs)
      new(**kwargs).call
    end

    def initialize(
      uid:,
      state:,
      client_id: default_client_id,
      client_secret: default_client_secret,
      post_form: nil
    )
      @uid = uid
      @state = state
      @client_id = client_id
      @client_secret = client_secret
      @post_form = post_form || Net::HTTP.method(:post_form)
    end

    def call
      response = post_form.call(AUTH_URI, request_params)
      payload = parse_payload(response.body)
      ensure_success!(payload)

      NextEngineAccount.upsert_tokens!(
        company_ne_id: payload.fetch("company_ne_id"),
        uid: payload.fetch("uid", uid),
        access_token: payload.fetch("access_token"),
        refresh_token: payload.fetch("refresh_token"),
        pic_ne_id: payload["pic_ne_id"],
        company_name: payload["company_name"],
        pic_name: payload["pic_name"],
        pic_kana: payload["pic_kana"],
        pic_mail_address: payload["pic_mail_address"]
      )
    end

    private

    attr_reader :uid, :state, :client_id, :client_secret, :post_form

    def request_params
      {
        "uid" => uid,
        "state" => state,
        "client_id" => client_id,
        "client_secret" => client_secret
      }
    end

    def parse_payload(body)
      JSON.parse(body)
    rescue JSON::ParserError => e
      raise ResponseError, "Next Engine auth response was not valid JSON: #{e.message}"
    end

    def ensure_success!(payload)
      return if payload["result"] == "success"

      message = payload["message"] || payload["error"] || "Next Engine authentication failed"
      raise ResponseError, message
    end

    def default_client_id
      Rails.application.credentials.dig(:next_engine, :client_id) || ENV["NEXT_ENGINE_CLIENT_ID"] || raise(
        ConfigurationError,
        "NEXT_ENGINE_CLIENT_ID or credentials.next_engine.client_id is required"
      )
    end

    def default_client_secret
      Rails.application.credentials.dig(:next_engine, :client_secret) || ENV["NEXT_ENGINE_CLIENT_SECRET"] || raise(
        ConfigurationError,
        "NEXT_ENGINE_CLIENT_SECRET or credentials.next_engine.client_secret is required"
      )
    end
  end
end
