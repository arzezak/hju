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

  Color = Data.define(:name, :state) do
    def self.named(name)
      state = COLOR_STATES.fetch(name.downcase) do
        choices = COLOR_STATES.keys.join(", ")
        raise Error, "Unknown color #{name}. Use one of: #{choices}."
      end

      new(name: name.downcase, state:)
    end
  end
end
