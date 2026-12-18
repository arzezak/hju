require "minitest/autorun"
require "webmock/minitest"
require "stringio"
require "tmpdir"
require "hju"

WebMock.disable_net_connect!

module TestSupport
  BRIDGE_HOST = "bridge.test".freeze
  KEY = "test-key".freeze
  LIGHTS_URL = "https://#{BRIDGE_HOST}/api/#{KEY}/lights".freeze
  FIXTURES = File.expand_path("fixtures", __dir__)

  def setup
    super
    @home = Dir.mktmpdir
    @env = {"HOME" => @home}
  end

  def teardown
    FileUtils.remove_entry(@home)
    super
  end

  def hju(*argv)
    stdout = StringIO.new
    stderr = StringIO.new

    status = begin
      Hju::CLI.new(stdout:, stderr:, env: @env).run(argv)
      0
    rescue SystemExit => exit_request
      exit_request.status
    end

    [status, stdout.string, stderr.string]
  end

  def write_config(settings = {"bridge_host" => BRIDGE_HOST, "key" => KEY})
    path = File.join(@home, ".config", "hju", "config.yml")
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, YAML.dump(settings))
  end

  def fixture(name)
    File.read(File.join(FIXTURES, name))
  end
end
