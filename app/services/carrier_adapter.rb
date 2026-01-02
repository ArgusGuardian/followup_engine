class CarrierAdapter
  attr_reader :carrier

  def initialize(carrier)
    @carrier = carrier
  end

  def send(to:, body:, media: nil)
    case carrier.channel
    when 'whatsapp'
      WhatsappService.new(carrier).send(to: to, body: body, media: media)
    when 'sms'
      SmsService.new(carrier).send(to: to, body: body)
    else
      raise ArgumentError, "Unknown carrier channel: #{carrier.channel}"
    end
  end
end
