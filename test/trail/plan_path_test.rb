require_relative "trail_helper"

class TrailPlanPathTest < TrailTest
  def test_stores_paths_under_home_with_tilde
    plan = File.join(@home, "handoff", "x-plan.md")
    FileUtils.mkdir_p(File.dirname(plan))
    File.write(plan, "")

    assert_equal "~/handoff/x-plan.md", Trail::PlanPath.normalize(plan, home: @home)
  end

  def test_keeps_paths_outside_home_absolute
    plan = File.join(@home, "x-plan.md")
    File.write(plan, "")

    assert_equal plan, Trail::PlanPath.normalize(plan, home: "/nonexistent-home")
  end

  def test_expands_tilde_before_checking
    File.write(File.join(@home, "x-plan.md"), "")
    original_home = ENV["HOME"]
    ENV["HOME"] = @home

    assert_equal "~/x-plan.md", Trail::PlanPath.normalize("~/x-plan.md")
  ensure
    ENV["HOME"] = original_home
  end

  def test_refuses_missing_files_and_directories
    assert_raises(Trail::Error) { Trail::PlanPath.normalize(File.join(@home, "missing.md")) }
    assert_raises(Trail::Error) { Trail::PlanPath.normalize(@home) }
  end
end
