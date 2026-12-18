require "json"
require "net/http"
require "openssl"

module Hju
  class Bridge
    CONNECTION_OPTIONS = {
      use_ssl: true,
      verify_mode: OpenSSL::SSL::VERIFY_NONE,
      open_timeout: 5,
      read_timeout: 5
    }.freeze

    NETWORK_ERRORS = [
      SocketError,
      SystemCallError,
      Timeout::Error,
      OpenSSL::SSL::SSLError
    ].freeze

    def initialize(host:, key:)
      @host = host
      @key = key
    end

    def lights
      call("GET", "lights").map do |identifier, attributes|
        Light.from_bridge(identifier, attributes)
      end
    end

    def switch(reference, on:, brightness: nil, color: nil)
      light = find(reference)
      raise Error, "#{light.name} is unreachable." unless light.reachable

      state = {on:}
      state[:bri] = Light.bridge_brightness(brightness) if brightness
      state.merge!(color.state) if color
      call("PUT", "lights/#{light.identifier}/state", JSON.generate(state))
      light
    end

    private

    def find(reference)
      lights.find { |light| light.matches?(reference) } ||
        raise(Error, "No light matches #{reference}. Run `hju lights`.")
    end

    def call(verb, resource, body = nil)
      response = request(verb, "/api/#{@key}/#{resource}", body)

      unless response.is_a?(Net::HTTPSuccess)
        raise Error, "The bridge at #{@host} answered #{response.code}."
      end

      accepted(JSON.parse(response.body))
    rescue *NETWORK_ERRORS => error
      raise Error, "Could not reach the bridge at #{@host}: #{error.message}"
    rescue JSON::ParserError
      raise Error, "The bridge at #{@host} sent a reply that is not JSON."
    end

    def request(verb, path, body)
      Net::HTTP.start(@host, 443, **CONNECTION_OPTIONS) do |http|
        http.send_request(verb, path, body)
      end
    end

    def accepted(reply)
      rejection = reply.dig(0, "error", "description") if reply.is_a?(Array)
      raise Error, "The bridge refused the request: #{rejection}." if rejection

      reply
    end
  end
end
