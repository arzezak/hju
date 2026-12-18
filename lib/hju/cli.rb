module Hju
  class CLI
    USAGE = <<~TEXT.freeze
      Usage: hju COMMAND

      Commands:
        lights       List the lights on the bridge
        on LIGHT     Turn a light on, by ID or name
        off LIGHT    Turn a light off, by ID or name
        version      Print the version
        help         Show this help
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

    def bridge
      config = Config.new(env: @env)
      Bridge.new(host: config.bridge_host, key: config.key)
    end
  end
end
