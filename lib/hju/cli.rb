require "optparse"

module Hju
  class CLI
    USAGE = <<~TEXT.freeze
      Usage: hju COMMAND

      Commands:
        lights                List the lights on the bridge
        on LIGHT [OPTIONS]    Turn a light on
        off LIGHT             Turn a light off
        version               Print the version
        help                  Show this help

      Options for on:
        --brightness PERCENT    A whole number from 1 to 100
        --color NAME            A color from the list below

      LIGHT is a light's ID or its name.
      Colors: #{COLOR_STATES.keys.join(", ")}
    TEXT

    UNKNOWN_COMMAND = "Unknown command. Run `hju help`.".freeze

    LIGHT_HEADERS = %w[ID NAME STATE BRIGHTNESS COLOR REACHABLE].freeze

    def initialize(stdout: $stdout, stderr: $stderr, env: ENV)
      @stdout = stdout
      @stderr = stderr
      @env = env
    end

    def run(argv)
      case argv
      in ["lights"] then list_lights
      in ["on", reference, *arguments] then switch_on(reference, arguments)
      in ["off", reference] then switch_off(reference)
      in ["version" | "--version"] then @stdout.puts(VERSION)
      in [] | ["help" | "--help" | "-h"] then @stdout.puts(USAGE)
      else raise Error, UNKNOWN_COMMAND
      end
    rescue Error => error
      @stderr.puts(error.message)
      exit(1)
    end

    private

    def list_lights
      rows = bridge.lights.map do |light|
        [
          light.identifier,
          light.name,
          light.on ? "on" : "off",
          "#{light.brightness}%",
          light.color&.name || "-",
          light.reachable ? "yes" : "no"
        ]
      end

      @stdout.puts(Table.render(LIGHT_HEADERS, rows))
    end

    def switch_on(reference, arguments)
      options = light_options(arguments)
      light = bridge.switch(reference, on: true, **options)
      @stdout.puts("#{light.name} is #{summary(**options)}.")
    end

    def switch_off(reference)
      light = bridge.switch(reference, on: false)
      @stdout.puts("#{light.name} is off.")
    end

    def light_options(arguments)
      options = {}
      parser = OptionParser.new

      parser.on("--brightness PERCENT") do |level|
        options[:brightness] = percentage(level)
      end

      parser.on("--color NAME") do |name|
        options[:color] = Color.named(name)
      end

      raise Error, UNKNOWN_COMMAND unless parser.parse(arguments).empty?

      options
    rescue OptionParser::ParseError => error
      raise Error, "#{error.message.capitalize}. Run `hju help`."
    end

    def percentage(level)
      percent = Integer(level, 10, exception: false)
      return percent if (1..100).cover?(percent)

      raise Error, "Brightness must be a whole number from 1 to 100."
    end

    def summary(brightness: nil, color: nil)
      details = [color && "in #{color.name}", brightness && "at #{brightness}%"]
      ["on", *details.compact].join(" ")
    end

    def bridge
      config = Config.new(env: @env)
      Bridge.new(host: config.bridge_host, key: config.key)
    end
  end
end
