class CreateCampaigns < ActiveRecord::Migration[7.1]
  def change
    create_table :campaigns, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.references :trigger_source_list, null: false, foreign_key: { to_table: :contact_lists }, type: :uuid
      t.string :name, null: false
      t.string :status, null: false, default: 'draft'

      t.timestamps
    end

    add_index :campaigns, [:brand_id, :name]
    add_index :campaigns, :status
  end
end
