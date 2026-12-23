require 'fluent/parser'
require 'json'

module Fluent
  module Plugin
    class JSONInJSONParser < Parser
      Plugin.register_parser('json_in_json', self)

      config_set_default :time_key, 'time'
      config_set_default :time_type, :float

      def configure(conf)
        if conf.has_key?('time_format')
          conf['time_type'] ||= 'string'
        end

        super
      end

      def parse(text)
        # Tail inputs can be binary strings. Validate before matching UTF-8 fields.
        text = text.dup.force_encoding(Encoding::UTF_8) if text.encoding == Encoding::BINARY
        return yield(nil, nil) unless text.valid_encoding?

        record = JSON.parse(text, allow_duplicate_key: true)
        return yield(nil, nil) unless record.is_a?(Hash)

        values = {}

        record.each do |k, v|
          if v.is_a?(String) && /\A\s*[\{\[]/.match?(v)
            begin
              deserialized = JSON.parse(v, allow_duplicate_key: true)
              if deserialized.is_a?(Hash)
                values.merge!(deserialized)
                record.delete k
              elsif deserialized.is_a?(Array)
                values[k] = deserialized
              end
            rescue JSON::ParserError
              # continue if failed to parse record
            end
          end
        end
        record.merge!(values)

        time, record = convert_values(parse_time(record), record)

        yield time, record
      rescue JSON::ParserError
        yield nil, nil
      end
    end
  end
end
