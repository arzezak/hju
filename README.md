# hju

A command-line client for a Philips Hue bridge on your local network. It lists the lights, turns them on and off and sets their brightness and color.

```
$ hju lights
ID  NAME    STATE  BRIGHTNESS  COLOR  REACHABLE
1   Living  off    50%         warm   no
3   Desk    on     100%        red    yes

$ hju off Desk
Desk is off.

$ hju on 3
Desk is on.

$ hju on Desk --brightness 50
Desk is on at 50%.

$ hju on Desk --color red --brightness 100
Desk is on in red at 100%.
```

`on` and `off` take a light's ID or its name. Quote a name that has spaces: `hju on "Living 1"`. `--brightness` takes a whole number from 1 to 100. `--color` takes one of `red`, `orange`, `yellow`, `green`, `blue`, `purple`, `pink`, or a white: `warm`, `white`, `cool`. `lights` shows the nearest of those names, or `-` for a light without color.

## Install

hju needs Ruby 3.4 or later. It is not on RubyGems yet: clone the repository, run `bundle install` and use `bundle exec exe/hju`.

## Set up

hju reads `~/.config/hju/config.yml`:

```yaml
bridge_host: ecb5fa000000.local
key: the-application-key-of-your-bridge
```

- `bridge_host` is the bridge's hostname or IP address. `dns-sd -B _hue._tcp` finds it on a Mac.
- `key` is an application key. To create one, press the button on the bridge, then within 30 seconds run `curl -sk -X POST https://BRIDGE_HOST/api -d '{"devicetype":"hju"}'` and copy `username` from the reply.

Keep the file private (`chmod 600`): the key gives full control of the bridge.

## Limits

- hju works only on the same network as the bridge.
- It does not verify the bridge's TLS certificate, which names the bridge ID and not its hostname.

## Development

`bundle exec rake` runs the tests and the linter. No test touches the network.
