module Hju
  FULL_BRIGHTNESS = 254.0

  Light = Data.define(
    :identifier, :name, :on, :brightness, :color, :reachable
  ) do
    def self.from_bridge(identifier, attributes)
      state = attributes.fetch("state")

      new(
        identifier:,
        name: attributes.fetch("name"),
        on: state.fetch("on"),
        brightness: (state.fetch("bri", 0) / FULL_BRIGHTNESS * 100).round,
        color: Color.nearest(state),
        reachable: state.fetch("reachable")
      )
    end

    def self.bridge_brightness(percent)
      (percent / 100.0 * FULL_BRIGHTNESS).round
    end

    def matches?(reference)
      [identifier, name.downcase].include?(reference.downcase)
    end
  end
end
