# fluent-plugin-json-in-json-2

[![CI](https://github.com/alikhil/fluent-plugin-json-in-json/actions/workflows/ci.yml/badge.svg)](https://github.com/alikhil/fluent-plugin-json-in-json/actions/workflows/ci.yml)
[![Gem version](https://badge.fury.io/rb/fluent-plugin-json-in-json-2.svg)](https://rubygems.org/gems/fluent-plugin-json-in-json-2)

The `json_in_json` parser decodes a JSON log line and expands JSON strings in its top-level fields. This is useful when a container runtime wraps an application's structured logs in a string.

Given this input

```json
{"stream":"stdout","log":"{\"message\":\"ready\",\"count\":5}","tags":"[\"api\",\"blue\"]"}
```

the parser emits this record

```json
{"stream":"stdout","message":"ready","count":5,"tags":["api","blue"]}
```

## Install

Use the gem command from the Ruby environment that runs Fluentd.

```sh
fluent-gem install fluent-plugin-json-in-json-2
```

For Bundler, add `gem 'fluent-plugin-json-in-json-2', '~> 1.1'` to your Gemfile and run `bundle install`.

## Configure Fluentd

Use a separate, writable position file for each tail input. Adjust the paths and tag for your deployment.

```conf
<source>
  @type tail
  path /var/log/myapp/*.log
  pos_file /var/log/fluent/myapp.pos
  tag myapp
  read_from_head true
  <parse>
    @type json_in_json
    time_key time
    time_format %Y-%m-%dT%H:%M:%S.%NZ
  </parse>
</source>

<match myapp>
  @type stdout
</match>
```

The example accepts timestamps such as `2026-12-23T12:15:00.123Z`. Omit `time_format` for numeric Unix timestamps. Fluentd removes the time field by default. Set `keep_time_key true` to retain it.

## Parsing rules

- The input must be a UTF-8 JSON object. Invalid input, including a truncated outer object, produces a parser mismatch.
- Each top-level string containing a JSON object is replaced by its fields. A JSON array stays under the original key. Expansion runs once.
- Ordinary strings and malformed embedded JSON stay unchanged.
- Embedded fields overwrite outer fields with the same name, including `time`. Later embedded objects win on collisions. Duplicate keys within an object use the last value. Avoid expanding untrusted data into fields you use for routing or access decisions.
- Ruby's JSON parser limits nesting to 100 levels per parse. A deeper outer record fails to parse. A deeper embedded value stays a string.

See the [changelog](CHANGELOG.md) for upgrade notes.

## Development

```sh
bundle install
bundle exec rake test
gem build fluent-plugin-json-in-json.gemspec
bash test/smoke.sh fluent-plugin-json-in-json-2-*.gem
```

CI covers Ruby 3.3, 3.4 and 4.0 with current compatible Fluentd releases and includes a Fluentd 1.16 compatibility job.

This project continues the work of [Gavin M. Roy](https://github.com/gmr/fluent-plugin-json-in-json) and [Arcadiy Ivanov](https://github.com/arcivanov/fluent-plugin-json-in-json).
