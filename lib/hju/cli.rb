module Hju
  class CLI
    USAGE = <<~TEXT.freeze
      Usage: hju COMMAND

      Commands:
        lights                       List the lights on the bridge
        on LIGHT [--brightness N]    Turn a light on, at N percent if given
        off LIGHT                    Turn a light off
        version                      Print the version
        help                         Show this help

      LIGHT is a light's ID or its name.
    TEXT

    LIGHT_HEADERS = %w[ID NAME STATE BRIGHTNESS REACHABLE].freeze

    def initialize(stdout: $stdout, stderr: $stderr, env: ENV)
      @stdout = stdout
      @stderr = stderr
      @env = env
    end

    def run(argv)
      case argv
      in ["lights"] then list_lights
      in ["on" | "off" => state, reference] then switch(reference, state)
      in ["on", reference, "--brightness", level] then dim(reference, level)
      in ["version" | "--version"] then @stdout.puts(VERSION)
      in [] | ["help" | "--help" | "-h"] then @stdout.puts(USAGE)
      else raise Error, "Unknown command. Run `hju help`."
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
          light.reachable ? "yes" : "no"
        ]
      end

      @stdout.puts(Table.render(LIGHT_HEADERS, rows))
    end

    def switch(reference, state)
      light = bridge.switch(reference, on: state == "on")
      @stdout.puts("#{light.name} is #{state}.")
    end

    def dim(reference, level)
      brightness = Integer(level, 10, exception: false)

      unless (1..100).cover?(brightness)
        raise Error, "Brightness must be a whole number from 1 to 100."
      end

      light = bridge.switch(reference, on: true, brightness:)
      @stdout.puts("#{light.name} is on at #{brightness}%.")
    end

    def bridge
      config = Config.new(env: @env)
      Bridge.new(host: config.bridge_host, key: config.key)
    end
  end
end
