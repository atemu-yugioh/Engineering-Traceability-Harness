require 'bundler/setup'
require 'json_schemer'
require 'pathname'
require 'uri'
require 'yaml'
require_relative 'trace_validation'

module SchemaValidation
  class Adapter
    def initialize(core_root)
      @core_root = core_root
      @types = YAML.load_file(File.join(core_root, 'entity-types.yaml')).fetch('entity_types')
      @schemas = Dir.glob(File.join(core_root, 'schemas', '*.yaml')).map { |path| YAML.load_file(path) }.each_with_object({}) { |schema, registry| registry[schema.fetch('$id')] = schema }
    end

    def validate(artifact)
      definition = @types[artifact['type']]
      return [TraceValidation::Diagnostic.new('SCHEMA_TYPE_UNKNOWN', artifact['__path'], "Unknown entity type #{artifact['type']}")] unless definition && definition['schema']
      path = File.join(@core_root, definition['schema'])
      schema = YAML.load_file(path)
      schemer = JSONSchemer.schema(schema, base_uri: schema.fetch('$id'), ref_resolver: method(:resolve_ref))
      schemer.validate(artifact.reject { |key, _| key == '__path' }).map do |error|
        TraceValidation::Diagnostic.new('SCHEMA_VALIDATION_FAILED', artifact['__path'], "#{error['type']} at #{error['data_pointer']}")
      end
    end

    private

    def resolve_ref(uri)
      reference = URI(uri.to_s)
      reference.fragment = nil
      @schemas[reference.to_s]
    end
  end
end
