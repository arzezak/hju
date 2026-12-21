module Hju
  COLOR_STATES = {
    "red" => {hue: 0, sat: 254},
    "orange" => {hue: 5500, sat: 254},
    "yellow" => {hue: 12750, sat: 254},
    "green" => {hue: 25500, sat: 254},
    "blue" => {hue: 46920, sat: 254},
    "purple" => {hue: 49500, sat: 254},
    "pink" => {hue: 56100, sat: 254},
    "warm" => {ct: 454},
    "white" => {ct: 250},
    "cool" => {ct: 153}
  }.freeze

  HUE_CIRCLE = 65536

  Color = Data.define(:name, :state) do
    def self.named(name)
      state = COLOR_STATES.fetch(name.downcase) do
        choices = COLOR_STATES.keys.join(", ")
        raise Error, "Unknown color #{name}. Use one of: #{choices}."
      end

      new(name: name.downcase, state:)
    end

    def self.nearest(light_state)
      case light_state["colormode"]
      when "ct"
        temperature = light_state.fetch("ct")
        closest(:ct) { |candidate| (candidate - temperature).abs }
      when "hs", "xy"
        hue = light_state.fetch("hue")
        closest(:hue) { |candidate| hue_distance(candidate, hue) }
      end
    end

    def self.closest(attribute)
      candidates = COLOR_STATES.select { |_, state| state.key?(attribute) }

      name, state = candidates.min_by do |_, candidate|
        yield candidate.fetch(attribute)
      end

      new(name:, state:)
    end
    private_class_method :closest

    def self.hue_distance(first, second)
      distance = (first - second).abs
      [distance, HUE_CIRCLE - distance].min
    end
    private_class_method :hue_distance
  end
end
