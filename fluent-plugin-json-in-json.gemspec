# coding: utf-8
Gem::Specification.new do |spec|
  spec.name          = "fluent-plugin-json-in-json-2"
  spec.version       = "1.1.0"
  spec.authors       = ["Gavin M. Roy", "Arcadiy Ivanov", "Alik Khilazhev"]
  spec.email         = ["gavinmroy@gmail.com", "arcadiy@ivanov.biz", "alikhil@mail.ru"]
  spec.description   = %q{Expand embedded JSON objects and arrays in Fluentd log records}
  spec.summary       = "Fluentd parser for nested JSON strings"
  spec.homepage      = "https://github.com/alikhil/fluent-plugin-json-in-json"
  spec.license       = "BSD"

  spec.files         = Dir["lib/**/*.rb", "README.md", "CHANGELOG.md"]
  spec.required_ruby_version = ">= 2.7"
  spec.metadata = { "source_code_uri" => spec.homepage, "changelog_uri" => "#{spec.homepage}/blob/master/CHANGELOG.md" }
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency 'fluentd', ['>= 0.14.0', '< 2']
  spec.add_runtime_dependency 'json', '>= 2.21', '< 4'
end
