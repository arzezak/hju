require "test_helper"

class CLITest < Minitest::Test
  include TestSupport

  def test_lights_lists_every_light_on_the_bridge
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))

    status, stdout, stderr = hju("lights")

    assert_equal 0, status
    assert_empty stderr

    assert_equal <<~TABLE, stdout
      ID  NAME    STATE  BRIGHTNESS  COLOR  REACHABLE
      1   Living  off    50%         warm   no
      3   Desk    on     100%        red    yes
    TABLE
  end

  def test_lights_names_the_color_nearest_to_the_hue
    assert_equal "red", listed_color(colormode: "xy", hue: 65497)
    assert_equal "blue", listed_color(colormode: "hs", hue: 46000)
  end

  def test_lights_shows_a_dash_for_a_light_without_color
    assert_equal "-", listed_color
  end

  def test_lights_explains_a_missing_config
    status, stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_empty stdout
    assert_match(/No config found at .*hju\/config\.yml/, stderr)
  end

  def test_lights_names_the_setting_missing_from_the_config
    write_config("bridge_host" => BRIDGE_HOST)

    status, _stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_match(/key is missing/, stderr)
  end

  def test_lights_reports_a_key_the_bridge_rejects
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("unauthorized.json"))

    status, stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "The bridge refused the request: unauthorized user.\n", stderr
  end

  def test_lights_reports_a_bridge_it_cannot_reach_without_printing_the_key
    write_config
    stub_request(:get, LIGHTS_URL).to_timeout

    status, _stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_match(/Could not reach the bridge at bridge\.test/, stderr)
    refute_includes stderr, KEY
  end

  def test_on_turns_a_light_on_by_name
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: true)

    status, stdout, stderr = hju("on", "desk")

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is on.\n", stdout
    assert_requested switch
  end

  def test_off_turns_a_light_off_by_identifier
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: false)

    status, stdout, stderr = hju("off", "3")

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is off.\n", stdout
    assert_requested switch
  end

  def test_lights_reports_an_error_status_from_the_bridge
    write_config
    stub_request(:get, LIGHTS_URL).to_return(status: 500)

    status, stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "The bridge at bridge.test answered 500.\n", stderr
  end

  def test_lights_reports_a_reply_that_is_not_json
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: "<html></html>")

    status, stdout, stderr = hju("lights")

    assert_equal 1, status
    assert_empty stdout

    assert_equal(
      "The bridge at bridge.test sent a reply that is not JSON.\n",
      stderr
    )
  end

  def test_on_sets_the_brightness
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: true, bri: 127)

    status, stdout, stderr = hju("on", "Desk", "--brightness", "50")

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is on at 50%.\n", stdout
    assert_requested switch
  end

  def test_on_sets_the_color
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: true, hue: 0, sat: 254)

    status, stdout, stderr = hju("on", "Desk", "--color", "Red")

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is on in red.\n", stdout
    assert_requested switch
  end

  def test_on_sets_a_white_by_its_temperature
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: true, ct: 454)

    status, stdout, stderr = hju("on", "Desk", "--color", "warm")

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is on in warm.\n", stdout
    assert_requested switch
  end

  def test_on_sets_the_color_and_the_brightness_together
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))
    switch = stub_switch(light: 3, on: true, bri: 254, hue: 0, sat: 254)

    status, stdout, stderr = hju(
      "on", "Desk", "--color", "red", "--brightness", "100"
    )

    assert_equal 0, status
    assert_empty stderr
    assert_equal "Desk is on in red at 100%.\n", stdout
    assert_requested switch
  end

  def test_on_rejects_a_color_it_does_not_know
    write_config

    status, stdout, stderr = hju("on", "Desk", "--color", "beige")

    assert_equal 1, status
    assert_empty stdout
    assert_match(/\AUnknown color beige\. Use one of: red, /, stderr)
  end

  def test_on_rejects_an_option_it_does_not_know
    write_config

    status, stdout, stderr = hju("on", "Desk", "--blink")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Invalid option: --blink. Run `hju help`.\n", stderr
  end

  def test_on_rejects_a_stray_argument
    write_config

    status, stdout, stderr = hju("on", "Desk", "extra")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Unknown command. Run `hju help`.\n", stderr
  end

  def test_on_rejects_a_brightness_out_of_range
    write_config

    status, stdout, stderr = hju("on", "Desk", "--brightness", "150")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Brightness must be a whole number from 1 to 100.\n", stderr
  end

  def test_on_rejects_a_brightness_that_is_not_a_number
    write_config

    status, stdout, stderr = hju("on", "Desk", "--brightness", "dim")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Brightness must be a whole number from 1 to 100.\n", stderr
  end

  def test_on_rejects_a_light_that_does_not_exist
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))

    status, stdout, stderr = hju("on", "Kitchen")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "No light matches Kitchen. Run `hju lights`.\n", stderr
  end

  def test_on_rejects_an_unreachable_light
    write_config
    stub_request(:get, LIGHTS_URL).to_return(body: fixture("lights.json"))

    status, stdout, stderr = hju("on", "Living")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Living is unreachable.\n", stderr
  end

  def test_help_prints_the_usage
    status, stdout, stderr = hju("help")

    assert_equal 0, status
    assert_empty stderr
    assert_equal Hju::CLI::USAGE, stdout
  end

  def test_version_prints_the_version
    status, stdout, _stderr = hju("version")

    assert_equal 0, status
    assert_equal "#{Hju::VERSION}\n", stdout
  end

  def test_an_unknown_command_fails
    status, stdout, stderr = hju("dance")

    assert_equal 1, status
    assert_empty stdout
    assert_equal "Unknown command. Run `hju help`.\n", stderr
  end

  private

  def listed_color(**state)
    write_config
    light = {name: "Desk", state: {on: true, reachable: true, **state}}
    stub_request(:get, LIGHTS_URL).to_return(body: JSON.generate("3" => light))

    _status, stdout, _stderr = hju("lights")

    stdout.lines.last.split.fetch(4)
  end
end
