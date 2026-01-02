class CreateInteractionLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :interaction_logs, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.references :workflow_enrollment, null: false, foreign_key: true, type: :uuid
      t.references :contact, null: false, foreign_key: true, type: :uuid
      t.references :carrier, null: false, foreign_key: true, type: :uuid
      t.datetime :sent_at
      t.string :status, null: false, default: 'pending'
      t.string :provider_message_id
      t.decimal :cost, precision: 10, scale: 4
      t.jsonb :provider_response, default: {}

      t.timestamps
    end

    add_index :interaction_logs, :status
    add_index :interaction_logs, :sent_at
    add_index :interaction_logs, :provider_message_id
  end
end
