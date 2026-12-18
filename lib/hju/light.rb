module Hju
  Light = Data.define(:identifier, :name, :on, :brightness, :reachable) do
    def self.from_bridge(identifier, attributes)
      state = attributes.fetch("state")

      new(
        identifier:,
        name: attributes.fetch("name"),
        on: state.fetch("on"),
        brightness: (state.fetch("bri", 0) / 254.0 * 100).round,
        reachable: state.fetch("reachable")
      )
    end

    def matches?(reference)
      [identifier, name.downcase].include?(reference.downcase)
    end
  end
end
