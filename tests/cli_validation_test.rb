require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'rbconfig'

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

  private

  def run_project(files)
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, '.harness'))
      FileUtils.cp_r(CORE, File.join(dir, '.harness'))
      File.write(File.join(dir, '.harness', 'harness.yaml'), "traceability:\n  root: traceability\n")
      traceability = File.join(dir, 'traceability')
      FileUtils.mkdir_p(traceability)
      files.each { |name, content| File.write(File.join(traceability, name), content) }
      out, err, status = Open3.capture3(RbConfig.ruby, CLI, 'validate', chdir: dir)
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
end
