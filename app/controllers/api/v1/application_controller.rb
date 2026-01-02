module Api
  module V1
    class ApplicationController < ActionController::API
      before_action :set_default_format

      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

      private

      def set_default_format
        request.format = :json
      end

      def render_success(data, status: :ok)
        render json: { success: true, data: data }, status: status
      end

      def render_error(message, status: :unprocessable_entity, errors: nil)
        response = { success: false, error: message }
        response[:errors] = errors if errors.present?
        render json: response, status: status
      end

      def record_not_found(exception)
        render_error(exception.message, status: :not_found)
      end

      def record_invalid(exception)
        render_error("Validation failed", status: :unprocessable_entity, errors: exception.record.errors.full_messages)
      end

      def current_brand
        @current_brand ||= Brand.first # TODO: Implement proper tenant resolution
      end
    end
  end
end
