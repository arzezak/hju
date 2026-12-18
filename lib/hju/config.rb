require "yaml"

module Hju
  class Config
    def initialize(env: ENV)
      @env = env
    end

    def bridge_host
      setting(:bridge_host)
    end

    def key
      setting(:key)
    end

    def path
      config_home = @env.fetch("XDG_CONFIG_HOME") { File.join(@env.fetch("HOME"), ".config") }

      File.join(config_home, "hju", "config.yml")
    end

    private

    def setting(name)
      settings.fetch(name) { raise Error, "#{name} is missing from #{path}." }
    end

    def settings
      @settings ||= load
    end

    def load
      raise Error, "No config found at #{path}. See the README to create it." unless File.exist?(path)

      YAML.safe_load_file(path, symbolize_names: true) || {}
    end
  end
end
