require 'yaml'
require_relative 'schema_validation'
require_relative 'trace_validation'

class ValidationRunner
  class ConfigurationError < StandardError; end

  def initialize(project_root)
    @project_root = project_root
    @config_path = File.join(project_root, '.harness', 'harness.yaml')
    raise ConfigurationError, "Missing #{@config_path}" unless File.file?(@config_path)
    @config = YAML.load_file(@config_path)
    @core = File.join(project_root, '.harness', 'core')
    @root = File.join(project_root, @config.fetch('traceability').fetch('root'))
    raise ConfigurationError, "Unreadable traceability root #{@root}" unless Dir.exist?(@root)
  end

  def validate
    artifacts = discover
    schema = SchemaValidation::Adapter.new(@core)
    diagnostics = artifacts.flat_map { |artifact| schema.validate(artifact) }
    invalid_paths = diagnostics.map(&:path)
    diagnostics.concat(TraceValidation::Validator.new(@core).validate(@root, artifacts: artifacts.reject { |artifact| invalid_paths.include?(artifact['__path']) }))
    [artifacts, diagnostics]
  end

  private

  def discover
    Dir.glob(File.join(@root, '**', '*.md')).flat_map do |file|
      File.read(file).scan(/^---\s*$\n(.*?)^---\s*$/m).each_with_index.map { |match, index| (YAML.load(match.first) || {}).merge('__path' => "#{file}##{index + 1}") }
    end
  end
end
