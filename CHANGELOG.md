# Changelog

## 1.1.0

- Replace the direct yajl-ruby dependency with the json gem. Thanks to [@Watson1978](https://github.com/Watson1978) for [PR #1](https://github.com/alikhil/fluent-plugin-json-in-json/pull/1).
- Reject invalid UTF-8 and non-object input as parser mismatches. Keep malformed embedded JSON as text.
- Preserve last-value-wins behavior for duplicate keys.
- Add regression tests, a Ruby and Fluentd CI matrix, and Dependabot updates.

### Upgrading from 1.0.2

The json dependency requires Ruby 2.7 or newer. Use a Ruby version supported by your Fluentd installation. The parser now rejects truncated outer objects that Yajl sometimes accepted. Each JSON parse has a 100-level nesting limit. Embedded values exceeding the limit stay as strings.
