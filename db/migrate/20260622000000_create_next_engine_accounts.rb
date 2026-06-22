class CreateNextEngineAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :next_engine_accounts do |t|
      t.string :company_ne_id, null: false
      t.string :uid, null: false
      t.string :pic_ne_id
      t.string :company_name
      t.string :pic_name
      t.string :pic_kana
      t.string :pic_mail_address
      t.text :access_token, null: false
      t.text :refresh_token, null: false
      t.datetime :access_token_expires_at, null: false
      t.datetime :refresh_token_expires_at, null: false
      t.datetime :last_authenticated_at, null: false

      t.timestamps
    end

    add_index :next_engine_accounts, :company_ne_id
    add_index :next_engine_accounts, :pic_ne_id
    add_index :next_engine_accounts, %i[company_ne_id uid], unique: true
  end
end
