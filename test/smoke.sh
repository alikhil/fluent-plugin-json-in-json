#!/usr/bin/env bash
# Run after building the gem and installing the bundle.
set -euo pipefail

work=$(mktemp -d)
pid=
cleanup() {
  if [[ -n "$pid" ]]; then
    kill -TERM "$pid" 2>/dev/null || true
    wait "$pid" || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

gem install --local --no-document --ignore-dependencies --install-dir "$work/gems" "$1"
fluentd=$(bundle exec ruby -e 'puts Gem.bin_path("fluentd", "fluentd")')
paths=$(bundle exec ruby -e 'puts Gem.path.join(File::PATH_SEPARATOR)')
export GEM_PATH="$work/gems:$paths"
cd "$work"
cat >input.log <<'JSON'
{"stream":"stdout","log":"{\"message\":\"ready\",\"count\":5}","tags":"[\"api\",\"blue\"]"}
JSON
cat >fluent.conf <<CONF
<source>
  @type tail
  path $work/input.log
  pos_file $work/input.pos
  tag example
  read_from_head true
  <parse>
    @type json_in_json
  </parse>
</source>
<match example>
  @type stdout
  <format>
    @type json
  </format>
</match>
CONF

ruby "$fluentd" --no-supervisor -q -c "$work/fluent.conf" >output.log 2>&1 &
pid=$!
for i in {1..30}; do
  if grep -q '"message":"ready"' output.log; then
    break
  fi
  kill -0 "$pid" 2>/dev/null || break
  sleep 1
done
cat output.log
ruby -rjson -e '
  expected = {"stream"=>"stdout", "message"=>"ready", "count"=>5, "tags"=>["api","blue"]}
  abort "Missing parsed event" unless File.foreach("output.log").any? { |line|
    line.start_with?("{") && JSON.parse(line) == expected
  }
'
