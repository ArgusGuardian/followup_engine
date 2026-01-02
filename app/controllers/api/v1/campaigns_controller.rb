module Api
  module V1
    class CampaignsController < ApplicationController
      before_action :set_campaign, only: [:show, :update]

      # GET /api/v1/campaigns
      def index
        campaigns = current_brand.campaigns.includes(:trigger_source_list, :steps).order(created_at: :desc)
        
        render_success(
          campaigns.map do |campaign|
            {
              id: campaign.id,
              name: campaign.name,
              status: campaign.status,
              trigger_list: {
                id: campaign.trigger_source_list.id,
                name: campaign.trigger_source_list.name
              },
              step_count: campaign.steps.count,
              enrollment_count: campaign.enrollments.count,
              created_at: campaign.created_at,
              updated_at: campaign.updated_at
            }
          end
        )
      end

      # POST /api/v1/campaigns
      def create
        campaign = current_brand.campaigns.new(campaign_create_params)
        
        if campaign.save
          # Create steps if provided
          if params[:steps].present?
            create_campaign_steps(campaign, params[:steps])
          end

          render_success(campaign_response(campaign), status: :created)
        else
          render_error("Failed to create campaign", errors: campaign.errors.full_messages)
        end
      end

      # GET /api/v1/campaigns/:id
      def show
        render_success(campaign_response(@campaign))
      end

      # PATCH/PUT /api/v1/campaigns/:id
      def update
        # Handle status updates
        if params[:status].present?
          unless Campaign.statuses.keys.include?(params[:status])
            return render_error("Invalid status. Must be one of: #{Campaign.statuses.keys.join(', ')}")
          end

          if @campaign.update(status: params[:status])
            render_success({
              id: @campaign.id,
              name: @campaign.name,
              status: @campaign.status,
              message: "Campaign status updated to #{@campaign.status}"
            })
          else
            render_error("Failed to update campaign", errors: @campaign.errors.full_messages)
          end
        # Handle other updates
        elsif campaign_update_params.present?
          if @campaign.update(campaign_update_params)
            render_success(campaign_response(@campaign))
          else
            render_error("Failed to update campaign", errors: @campaign.errors.full_messages)
          end
        else
          render_error("No valid parameters provided", status: :bad_request)
        end
      end

      private

      def set_campaign
        @campaign = current_brand.campaigns.includes(:steps, :trigger_source_list).find(params[:id])
      end

      def campaign_create_params
        params.require(:campaign).permit(:name, :trigger_source_list_id, :status)
      end

      def campaign_update_params
        params.require(:campaign).permit(:name, :trigger_source_list_id) if params[:campaign].present?
      end

      def create_campaign_steps(campaign, steps_params)
        steps_params.each do |step_params|
          campaign.steps.create!(
            template_id: step_params[:template_id],
            carrier_id: step_params[:carrier_id],
            step_order: step_params[:step_order],
            delay_value: step_params[:delay_value] || 0,
            delay_unit: step_params[:delay_unit] || 'minutes'
          )
        end
      end

      def campaign_response(campaign)
        {
          id: campaign.id,
          name: campaign.name,
          status: campaign.status,
          trigger_list: {
            id: campaign.trigger_source_list.id,
            name: campaign.trigger_source_list.name
          },
          steps: campaign.steps.order(:step_order).map do |step|
            {
              id: step.id,
              step_order: step.step_order,
              delay_value: step.delay_value,
              delay_unit: step.delay_unit,
              template: {
                id: step.template.id,
                name: step.template.name,
                content: step.template.content,
                message_type: step.template.message_type
              },
              carrier: {
                id: step.carrier.id,
                name: step.carrier.name,
                channel: step.carrier.channel
              }
            }
          end,
          enrollment_stats: {
            total: campaign.enrollments.count,
            pending: campaign.enrollments.pending.count,
            active: campaign.enrollments.active.count,
            completed: campaign.enrollments.completed.count,
            failed: campaign.enrollments.failed.count
          },
          created_at: campaign.created_at,
          updated_at: campaign.updated_at
        }
      end
    end
  end
end
