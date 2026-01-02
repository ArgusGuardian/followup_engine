require 'net/http'
require 'json'

class WhatsappService
  attr_reader :carrier

  def initialize(carrier)
    @carrier = carrier
  end

  def send(to:, body:, media: nil)
    # WAHA API configuration from carrier.configuration
    # Expected keys: base_url, session_name, api_key (optional)
    config = carrier.configuration
    base_url = config['base_url']
    session_name = config['session_name']
    api_key = config['api_key']

    raise ArgumentError, "Missing WAHA configuration (base_url and session_name required)" unless base_url && session_name

    # Step 1: Check if the number exists on WhatsApp
    chat_id = check_number_exists(base_url, session_name, api_key, to)
    unless chat_id
      raise ArgumentError, "Phone number #{to} is not registered on WhatsApp"
    end

    # Step 2: Send typing indicator
    send_typing(base_url, session_name, api_key, chat_id)

    # Small delay to make typing feel more natural
    sleep(0.5)

    # Step 3: Send the actual message
    if media.present?
      send_file_message(base_url, session_name, api_key, chat_id, body, media)
    else
      send_text_message(base_url, session_name, api_key, chat_id, body)
    end
  end

  private

  def check_number_exists(base_url, session_name, api_key, phone_number)
    # Remove any formatting from phone number (keep only digits and +)
    clean_number = phone_number.gsub(/[^\d+]/, '')
    clean_number = clean_number.sub(/^\+/, '') # Remove leading +
    
    uri = URI("#{base_url}/api/contacts/check-exists")
    uri.query = URI.encode_www_form(
      phone: clean_number,
      session: session_name
    )

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.read_timeout = 10

    request = Net::HTTP::Get.new(uri)
    request['X-Api-Key'] = api_key if api_key.present?

    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      # Return chatId if number exists, nil otherwise
      data['numberExists'] ? data['chatId'] : nil
    else
      raise "WAHA API error checking number: #{response.code} - #{response.body}"
    end
  rescue => e
    Rails.logger.error("Error checking WhatsApp number: #{e.message}")
    raise
  end

  def send_typing(base_url, session_name, api_key, chat_id)
    uri = URI("#{base_url}/api/sendPresence")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.read_timeout = 10
    
    request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
    request['X-Api-Key'] = api_key if api_key.present?

    payload = {
      session: session_name,
      chatId: chat_id,
      presence: 'typing'
    }

    request.body = payload.to_json
    response = http.request(request)
    
    unless response.code == '200' || response.code == '201'
      Rails.logger.warn("Failed to send typing indicator: #{response.code} - #{response.body}")
    end
  rescue => e
    # Don't fail the whole message if typing fails
    Rails.logger.warn("Error sending typing indicator: #{e.message}")
  end

  def send_text_message(base_url, session_name, api_key, chat_id, text)
    uri = URI("#{base_url}/api/sendText")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.read_timeout = 30
    
    request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
    request['X-Api-Key'] = api_key if api_key.present?

    payload = {
      session: session_name,
      chatId: chat_id,
      text: text
    }

    request.body = payload.to_json
    response = http.request(request)

    if response.code.to_i.between?(200, 299)
      result = JSON.parse(response.body)
      {
        success: true,
        message_id: result['id'] || result['messageId'],
        response: result
      }
    else
      raise "WAHA API Error sending text: #{response.code} - #{response.body}"
    end
  rescue => e
    Rails.logger.error("Error sending WhatsApp text: #{e.message}")
    raise
  end

  def send_file_message(base_url, session_name, api_key, chat_id, caption, media_url)
    uri = URI("#{base_url}/api/sendFile")
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    http.read_timeout = 60 # Longer timeout for file uploads
    
    request = Net::HTTP::Post.new(uri.path, 'Content-Type' => 'application/json')
    request['X-Api-Key'] = api_key if api_key.present?

    payload = {
      session: session_name,
      chatId: chat_id,
      caption: caption,
      file: {
        url: media_url,
        filename: File.basename(media_url)
      }
    }

    request.body = payload.to_json
    response = http.request(request)

    if response.code.to_i.between?(200, 299)
      result = JSON.parse(response.body)
      {
        success: true,
        message_id: result['id'] || result['messageId'],
        response: result
      }
    else
      raise "WAHA API Error sending file: #{response.code} - #{response.body}"
    end
  rescue => e
    Rails.logger.error("Error sending WhatsApp file: #{e.message}")
    raise
  end
end
