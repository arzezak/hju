require "json"
require "net/http"
require "openssl"

module Hju
  class Bridge
    TIMEOUT = 5
    NETWORK_ERRORS = [SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError].freeze

    def initialize(host:, key:)
      @host = host
      @key = key
    end

    def lights
      get("lights").map { |identifier, attributes| Light.from_bridge(identifier, attributes) }
    end

    private

    def get(resource)
      response = connection.get("/api/#{@key}/#{resource}")
      raise Error, "The bridge at #{@host} answered #{response.code}." unless response.is_a?(Net::HTTPSuccess)

      refuse_errors(JSON.parse(response.body))
    rescue *NETWORK_ERRORS => error
      raise Error, "Could not reach the bridge at #{@host}: #{error.message}"
    rescue JSON::ParserError
      raise Error, "The bridge at #{@host} sent a reply that is not JSON."
    end

    def refuse_errors(body)
      failure = Array.try_convert(body)&.filter_map { |entry| entry["error"] }&.first
      raise Error, "The bridge refused the request: #{failure["description"]}." if failure

      body
    end

    def connection
      Net::HTTP.new(@host, 443).tap do |http|
        http.use_ssl = true
        # The bridge's certificate names its bridge ID, not its hostname, so it cannot be verified by name.
        http.verify_mode = OpenSSL::SSL::VERIFY_NONE
        http.open_timeout = TIMEOUT
        http.read_timeout = TIMEOUT
      end
    end
  end
end
