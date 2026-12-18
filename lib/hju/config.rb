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

    private

    def setting(name)
      unless File.exist?(path)
        raise Error, "No config found at #{path}. See the README to create it."
      end

      settings = YAML.safe_load_file(path, symbolize_names: true) || {}
      settings.fetch(name) { raise Error, "#{name} is missing from #{path}." }
    end

    def path
      File.join(config_home, "hju", "config.yml")
    end

    def config_home
      @env.fetch("XDG_CONFIG_HOME") { File.join(@env.fetch("HOME"), ".config") }
    end
  end
end
