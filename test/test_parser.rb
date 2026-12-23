require_relative 'helper'
require 'fluent/test/driver/parser'
require 'fluent/plugin/parser_json_in_json'
require 'json'

class JsonInJsonParserTest < ::Test::Unit::TestCase
  def setup
    Fluent::Test.setup
    @parser = Fluent::Test::Driver::Parser.new(Fluent::Plugin::JSONInJSONParser)
  end

  def test_parse_float_time()
    @parser.configure('')
    @parser.instance.parse('{"time":1362020400,"host":"192.168.0.1","size":777,"method":"PUT","log_json":" {\\"field1\\":\\"field1 value\\",\\"field2\\":40}"}') { |time, record|
      assert_equal(event_time('2013-02-28 12:00:00 +0900').to_f, time.to_f)
      assert_equal({
                     'host'   => '192.168.0.1',
                     'size'   => 777,
                     'method' => 'PUT',
                     'field1' => 'field1 value',
                     'field2' => 40
                   }, record)
    }
    @parser.instance.parse('{"time":1362020400,"host":"192.168.0.1","size":777,"method":"PUT","log_json":"{\\"field1\\":"}') { |time, record|
      assert_equal(event_time('2013-02-28 12:00:00 +0900').to_f, time.to_f)
      assert_equal({
                     'host'   => '192.168.0.1',
                     'size'   => 777,
                     'method' => 'PUT',
                     'log_json' => '{"field1":'
                   }, record)
    }
    @parser.instance.parse('{"time":1362020400,"host":"192.168.0.1","size":777,"method":"PUT","log_json":"[\\"val1\\",\\"val2\\"]"}') { |time, record|
      assert_equal(event_time('2013-02-28 12:00:00 +0900').to_f, time.to_f)
      assert_equal({
                     'host'   => '192.168.0.1',
                     'size'   => 777,
                     'method' => 'PUT',
                     'log_json' => ['val1', 'val2']
                   }, record)
    }
  end

  def test_parse_string_time()
    @parser.configure("time_format %Y-%m-%dT%H:%M:%S.%NZ\nkeep_time_key true")
    @parser.instance.parse('{"log":"2018-06-26 13:20:44.075  INFO --- [pool-8-thread-3] outgoing","stream":"stdout","time":"2018-06-26T13:20:44.076022960Z"}') { |time, record|
      assert_equal(event_time('2018-06-26 13:20:44.076022960').to_f, time.to_f)
      assert_equal({
                    'log'=>'2018-06-26 13:20:44.075  INFO --- [pool-8-thread-3] outgoing',
                    'stream'=>'stdout',
                    'time'=>'2018-06-26T13:20:44.076022960Z'
                   }, record)
    }
  end

  def test_plain_text_with_brackets
    @parser.configure('')
    @parser.instance.parse('{ "log": " [ msg ] message  [ k ]", "stream": "stdout"}') { |time, record|
      assert_equal({
        'log'=> ' [ msg ] message  [ k ]',
        'stream'=>'stdout',
      }, record)
    }
  end

  def parse_line(line)
    @configured_parser ||= @parser.configure('').instance
    results = []
    @configured_parser.parse(line) { |time, record| results << [time, record] }
    assert_equal(1, results.size)
    results.first
  end

  def test_invalid_inputs
    ['{"log":"[1,2]"', '[]', 'null', '123', '"hello"', "{\"log\":\"\xff\"}".b,
     "{\"log\":\"\xff\"}".dup.force_encoding('UTF-8')].each do |line|
      assert_equal([nil, nil], parse_line(line))
    end
  end

  def test_binary_utf8
    line = JSON.generate('log' => JSON.generate('msg' => "caf\u00e9")).b
    assert_equal({'msg' => "caf\u00e9"}, parse_line(line).last)
  end

  def test_duplicate_keys_and_collisions
    line = '{"a":1,"a":2,"b":0,"log":"{\"b\":1,\"b\":2}"}'
    assert_equal({'a' => 2, 'b' => 2}, parse_line(line).last)
  end

  def test_nested_truncated_object_is_preserved
    line = JSON.generate('log' => '{"a":1')
    assert_equal({'log' => '{"a":1'}, parse_line(line).last)
  end

  def test_nesting_limit
    deep = '[' * 101 + '0' + ']' * 101
    assert_equal([nil, nil], parse_line('{"log":' + deep + '}'))
    assert_equal({'log' => deep}, parse_line(JSON.generate('log' => deep)).last)
    allowed = '[' * 100 + '0' + ']' * 100
    assert_equal(JSON.parse(allowed), parse_line(JSON.generate('log' => allowed)).last['log'])
  end
end
