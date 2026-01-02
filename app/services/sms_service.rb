require 'net/http'
require 'json'

class SmsService
  attr_reader :carrier

  def initialize(carrier)
    @carrier = carrier
  end

  def send(to:, body:)
    # GSM Gateway configuration from carrier.configuration
    # Expected keys: gateway_url, api_key, sender_id (optional)
    config = carrier.configuration
    gateway_url = config['gateway_url']
    api_key = config['api_key']
    sender_id = config['sender_id'] || 'FollowEngine'

    raise ArgumentError, "Missing GSM Gateway configuration" unless gateway_url && api_key

    # Prepare the request
    # Note: This is a generic implementation. You may need to adjust based on your GSM Gateway API
    uri = URI(gateway_url)
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    
    request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
    request['Authorization'] = "Bearer #{api_key}"

    payload = {
      to: to,
      from: sender_id,
      text: body
    }

    request.body = payload.to_json

    # Send the request
    response = http.request(request)

    if response.code.to_i.between?(200, 299)
      result = JSON.parse(response.body)
      {
        success: true,
        message_id: result['message_id'] || result['id'],
        response: result
      }
    else
      raise "GSM Gateway Error: #{response.code} - #{response.body}"
    end

  rescue StandardError => e
    {
      success: false,
      error: e.message,
      response: {}
    }
  end
end
