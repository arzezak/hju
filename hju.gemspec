require_relative "lib/hju/version"

Gem::Specification.new do |spec|
  spec.name = "hju"
  spec.version = Hju::VERSION
  spec.authors = ["Ariel Rzezak"]
  spec.summary = "A command-line client for a Philips Hue bridge on your local network"
  spec.description = "Lists the lights on a Philips Hue bridge, turns them on and off and sets their brightness and color, for people at a terminal and for agents in a shell."
  spec.homepage = "https://github.com/arzezak/hju"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.files = Dir["lib/**/*.rb", "exe/*", "LICENSE", "README.md"]
  spec.bindir = "exe"
  spec.executables = ["hju"]
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"
end
