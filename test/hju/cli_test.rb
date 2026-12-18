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
      ID  NAME    STATE  BRIGHTNESS  REACHABLE
      1   Living  off    50%         no
      3   Desk    on     100%        yes
    TABLE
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
    rejection = '[{"error":{"type":1,"address":"/lights","description":"unauthorized user"}}]'
    stub_request(:get, LIGHTS_URL).to_return(body: rejection)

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
end
