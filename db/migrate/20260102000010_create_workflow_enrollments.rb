class CreateWorkflowEnrollments < ActiveRecord::Migration[7.1]
  def change
    create_table :workflow_enrollments, id: :uuid do |t|
      t.references :campaign, null: false, foreign_key: true, type: :uuid
      t.references :contact, null: false, foreign_key: true, type: :uuid
      t.references :current_step, foreign_key: { to_table: :campaign_steps }, type: :uuid
      t.string :status, null: false, default: 'pending'
      t.datetime :next_execution_at
      t.text :failure_reason

      t.timestamps
    end

    add_index :workflow_enrollments, [:campaign_id, :contact_id], unique: true, name: 'index_enrollments_on_campaign_and_contact'
    add_index :workflow_enrollments, :status
    add_index :workflow_enrollments, :next_execution_at
  end
end
