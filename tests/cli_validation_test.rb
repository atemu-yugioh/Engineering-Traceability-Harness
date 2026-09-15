require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'rbconfig'
require 'yaml'

class CliValidationTest < Minitest::Test
  ROOT = File.expand_path('..', __dir__)
  CORE = File.join(ROOT, '.harness', 'core')
  CLI = File.join(ROOT, 'bin', 'harness')

  def test_valid_project
    result = run_project(chain)
    assert_equal 0, result[:status]
    assert_match(/Validation passed: 4 artifacts/, result[:out])
    assert_empty result[:err]
  end

  def test_schema_invalid_project
    result = run_project('bad.md' => "---\nid: BR-PAYMENT-001\ntype: business-rule\nstatus: draft\n---\n")
    assert_equal 1, result[:status]
    assert_match(/SCHEMA_VALIDATION_FAILED.*bad.md/, result[:out])
  end

  def test_trace_invalid_project
    result = run_project('uc.md' => "---\nid: UC-PAYMENT-001\ntype: use-case\ntitle: Pay\nstatus: draft\nactor: user\ngoal: Pay\ntrigger: Pay\nmain_flow: [{id: S1, actor: user, action: Pay}]\nrelations: {satisfies: [BR-PAYMENT-999]}\n---\n")
    assert_equal 1, result[:status]
    assert_match(/TRACE_TARGET_NOT_FOUND.*BR-PAYMENT-999/, result[:out])
  end

  def test_multiple_errors_accumulate
    result = run_project('bad.md' => "---\nid: BR-PAYMENT-001\ntype: business-rule\nstatus: draft\n---\n", 'uc.md' => "---\nid: UC-PAYMENT-001\ntype: use-case\ntitle: Pay\nstatus: draft\nactor: user\ngoal: Pay\ntrigger: Pay\nmain_flow: [{id: S1, actor: user, action: Pay}]\nrelations: {satisfies: [BR-PAYMENT-999]}\n---\n")
    assert_equal 1, result[:status]
    assert_match(/SCHEMA_VALIDATION_FAILED/, result[:out])
    assert_match(/TRACE_TARGET_NOT_FOUND/, result[:out])
  end

  def test_missing_config_is_infrastructure_error
    Dir.mktmpdir do |dir|
      out, err, status = Open3.capture3(RbConfig.ruby, CLI, 'validate', chdir: dir)
      assert_equal 2, status.exitstatus
      assert_match(/Configuration error: Missing/, err)
      assert_empty out
    end
  end

  def test_invalid_command_reports_usage_without_loading_project_configuration
    Dir.mktmpdir do |dir|
      out, err, status = Open3.capture3(RbConfig.ruby, CLI, 'unknown', chdir: dir)

      assert_equal 2, status.exitstatus
      assert_empty out
      assert_match(/Usage: harness validate \| harness feature readiness FEAT-\.\.\./, err)
    end
  end

  def test_feature_readiness_is_ready_when_all_business_rules_are_confirmed
    result = run_project(readiness_chain, argv: %w[feature readiness FEAT-001])

    assert_equal 0, result[:status]
    assert_match(/Feature FEAT-001: READY/, result[:out])
    assert_empty result[:err]
  end

  def test_feature_readiness_is_not_ready_without_business_rules
    result = run_project(readiness_chain(feature_business_rules: []), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/Feature FEAT-001: NOT_READY/, result[:out])
    assert_match(/FEATURE_READINESS_BUSINESS_RULES_MISSING/, result[:out])
  end

  def test_feature_readiness_requires_approved_business_rules
    result = run_project(readiness_chain(business_rule_status: 'draft'), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/FEATURE_READINESS_BUSINESS_RULE_NOT_APPROVED/, result[:out])
  end

  def test_feature_readiness_requires_confirmed_by
    result = run_project(readiness_chain(confirmed_by: []), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/FEATURE_READINESS_BUSINESS_RULE_CONFIRMED_BY_MISSING/, result[:out])
  end

  def test_feature_readiness_requires_confirmed_at
    result = run_project(readiness_chain(confirmed_at: nil), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/FEATURE_READINESS_BUSINESS_RULE_CONFIRMED_AT_MISSING/, result[:out])
  end

  def test_feature_readiness_rejects_schema_invalid_business_rules
    result = run_project(readiness_chain(business_rule_title: nil), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/SCHEMA_VALIDATION_FAILED.*br.md/, result[:out])
    refute_match(/FEATURE_READINESS_BUSINESS_RULE_SCHEMA_INVALID/, result[:out])
  end

  def test_feature_readiness_reuses_trace_failures
    result = run_project(readiness_chain(feature_business_rules: ['BR-PAYMENT-999']), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/TRACE_TARGET_NOT_FOUND.*BR-PAYMENT-999/, result[:out])
    refute_match(/FEATURE_READINESS_BUSINESS_RULE.*NOT_FOUND/, result[:out])
  end

  def test_feature_lifecycle_ready_does_not_imply_knowledge_readiness
    result = run_project(readiness_chain(feature_status: 'ready', business_rule_status: 'draft'), argv: %w[feature readiness FEAT-001])

    assert_equal 1, result[:status]
    assert_match(/Feature FEAT-001: NOT_READY/, result[:out])
    assert_match(/FEATURE_READINESS_BUSINESS_RULE_NOT_APPROVED/, result[:out])
  end

  private

  def run_project(files, argv: ['validate'])
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, '.harness'))
      FileUtils.cp_r(CORE, File.join(dir, '.harness'))
      File.write(File.join(dir, '.harness', 'harness.yaml'), "traceability:\n  root: traceability\n")
      traceability = File.join(dir, 'traceability')
      FileUtils.mkdir_p(traceability)
      files.each { |name, content| File.write(File.join(traceability, name), content) }
      out, err, status = Open3.capture3(RbConfig.ruby, CLI, *argv, chdir: dir)
      { out: out, err: err, status: status.exitstatus }
    end
  end

  def chain
    {
      'br.md' => "---\nid: BR-PAYMENT-001\ntype: business-rule\ntitle: Rule\nstatus: draft\n---\n",
      'uc.md' => "---\nid: UC-PAYMENT-001\ntype: use-case\ntitle: Pay\nstatus: draft\nactor: user\ngoal: Pay\ntrigger: Pay\nmain_flow: [{id: S1, actor: user, action: Pay}]\nrelations: {satisfies: [BR-PAYMENT-001]}\n---\n",
      'ac.md' => "---\nid: AC-PAYMENT-001\ntype: acceptance-criterion\ntitle: Accepted\nstatus: draft\nuse_case_id: UC-PAYMENT-001\n---\n",
      'tc.md' => "---\nid: TC-001\ntype: test-case\ntitle: Test\nstatus: draft\nacceptance_criteria: [AC-PAYMENT-001]\n---\n"
    }
  end

  def readiness_chain(feature_business_rules: ['BR-PAYMENT-001'], feature_status: 'draft', business_rule_status: 'approved', confirmed_by: ['reviewer'], confirmed_at: '2026-08-21', business_rule_title: 'Rule')
    provenance = {}
    provenance['confirmed_by'] = confirmed_by unless confirmed_by.nil?
    provenance['confirmed_at'] = confirmed_at unless confirmed_at.nil?
    business_rule = {
      'id' => 'BR-PAYMENT-001',
      'type' => 'business-rule',
      'status' => business_rule_status,
      'provenance' => provenance
    }
    business_rule['title'] = business_rule_title unless business_rule_title.nil?

    {
      'feature.md' => frontmatter('id' => 'FEAT-001', 'type' => 'feature', 'title' => 'Payments', 'status' => feature_status, 'summary' => 'Enable payments', 'business_rules' => feature_business_rules),
      'br.md' => frontmatter(business_rule)
    }
  end

  def frontmatter(metadata)
    "---\n#{YAML.dump(metadata).sub(/\A---\n/, '')}---\n"
  end
end
