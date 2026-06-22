class NextEngineAccount < ApplicationRecord
  encrypts :access_token, :refresh_token

  validates :company_ne_id, :uid, presence: true
  validates :company_ne_id, uniqueness: { scope: :uid }
  validates :access_token, :refresh_token, presence: true

  def self.upsert_tokens!(
    company_ne_id:,
    uid:,
    access_token:,
    refresh_token:,
    access_token_expires_at: 1.day.from_now,
    refresh_token_expires_at: 3.days.from_now,
    pic_ne_id: nil,
    company_name: nil,
    pic_name: nil,
    pic_kana: nil,
    pic_mail_address: nil
  )
    record = find_or_initialize_by(company_ne_id: company_ne_id, uid: uid)
    record.assign_attributes(
      pic_ne_id: pic_ne_id,
      company_name: company_name,
      pic_name: pic_name,
      pic_kana: pic_kana,
      pic_mail_address: pic_mail_address,
      access_token: access_token,
      refresh_token: refresh_token,
      access_token_expires_at: access_token_expires_at,
      refresh_token_expires_at: refresh_token_expires_at,
      last_authenticated_at: Time.current
    )
    record.save!
    record
  end
end
