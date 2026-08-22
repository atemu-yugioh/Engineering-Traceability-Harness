require 'yaml'

module TraceValidation
  Diagnostic = Struct.new(:code, :path, :message)

  class Validator
    def initialize(core_root)
      @relations = YAML.load_file(File.join(core_root, 'relation-types.yaml')).fetch('relations')
      @extractions = YAML.load_file(File.join(core_root, 'trace-extraction.yaml')).fetch('extractions')
    end

    def validate(root, artifacts: nil)
      artifacts ||= discover(root)
      index, diagnostics = index_artifacts(artifacts)
      edges(artifacts).each do |edge|
        definition = @relations[edge[:relation]]
        unless definition
          diagnostics << Diagnostic.new('TRACE_RELATION_UNKNOWN', edge[:path], "Unknown relation #{edge[:relation]}")
          next
        end
        unless definition.fetch('from', []).include?(edge[:source]['type'])
          diagnostics << Diagnostic.new('TRACE_SOURCE_TYPE_NOT_ALLOWED', edge[:path], "#{edge[:source]['type']} cannot use #{edge[:relation]}")
        end
        target = index[edge[:target]]
        unless target
          diagnostics << Diagnostic.new('TRACE_TARGET_NOT_FOUND', edge[:path], "Target #{edge[:target]} was not found")
          next
        end
        unless definition.fetch('to', []).include?(target['type'])
          diagnostics << Diagnostic.new('TRACE_TARGET_TYPE_NOT_ALLOWED', edge[:path], "#{edge[:target]} is not an allowed #{edge[:relation]} target")
        end
      end
      duplicate_edges(artifacts).each { |edge| diagnostics << Diagnostic.new('TRACE_RELATION_DUPLICATE', edge[:path], "Duplicate #{edge[:relation]} edge to #{edge[:target]}") }
      diagnostics
    end

    private

    def discover(root)
      Dir.glob(File.join(root, '**', '*.md')).flat_map do |file|
        File.read(file).scan(/^---\s*$\n(.*?)^---\s*$/m).each_with_index.map do |match, index|
          metadata = YAML.load(match.first) || {}
          metadata.merge('__path' => "#{file}##{index + 1}")
        end
      end
    end

    def index_artifacts(artifacts)
      index, diagnostics = {}, []
      artifacts.each do |artifact|
        if index[artifact['id']]
          diagnostics << Diagnostic.new('ARTIFACT_ID_DUPLICATE', artifact['__path'], "Duplicate ID #{artifact['id']} conflicts with #{index[artifact['id']]['__path']}")
        else
          index[artifact['id']] = artifact
        end
      end
      [index, diagnostics]
    end

    def edges(artifacts)
      artifacts.flat_map { |artifact| extract(artifact) }
    end

    def extract(artifact)
      @extractions.flat_map do |rule|
        value = rule.fetch('path').split('.').reduce(artifact) { |memo, key| memo.is_a?(Hash) ? memo[key] : nil }
        if rule['relation_from_key'] && value.is_a?(Hash)
          value.flat_map { |relation, targets| make_edges(artifact, relation, targets) }
        else
          make_edges(artifact, rule['relation'], value)
        end
      end
    end

    def make_edges(artifact, relation, value)
      targets = value.is_a?(Array) ? value : (value.nil? ? [] : [value])
      targets.map { |target| { source: artifact, relation: relation, target: target, path: artifact['__path'] } }
    end

    def duplicate_edges(artifacts)
      seen, duplicates = {}, []
      edges(artifacts).each do |edge|
        key = [edge[:source]['id'], edge[:relation], edge[:target]]
        seen[key] ? duplicates << edge : seen[key] = true
      end
      duplicates
    end
  end
end
