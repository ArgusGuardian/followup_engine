class CreateCampaignSteps < ActiveRecord::Migration[7.1]
  def change
    create_table :campaign_steps, id: :uuid do |t|
      t.references :campaign, null: false, foreign_key: true, type: :uuid
      t.references :template, null: false, foreign_key: true, type: :uuid
      t.references :carrier, null: false, foreign_key: true, type: :uuid
      t.integer :step_order, null: false
      t.integer :delay_value, null: false, default: 0
      t.string :delay_unit, null: false, default: 'minutes'

      t.timestamps
    end

    add_index :campaign_steps, [:campaign_id, :step_order], unique: true
  end
end
