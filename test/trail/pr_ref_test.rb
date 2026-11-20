require_relative "trail_helper"

class TrailPrRefTest < TrailTest
  VALID = {
    "https://github.com/acme/widgets/pull/12345" => ["acme", "widgets", 12_345],
    "https://github.com/acme/widgets/pull/12345/files" => ["acme", "widgets", 12_345],
    "https://github.com/llhhaa/llhhaa.github.io/pull/7#issuecomment-1" => ["llhhaa", "llhhaa.github.io", 7],
    "  https://github.com/a/b/pull/1?w=1\n" => ["a", "b", 1]
  }.freeze

  INVALID = [
    "https://github.com/acme/widgets/issues/12345",
    "https://github.com/acme/widgets/pull/",
    "http://github.com/acme/widgets/pull/1",
    "https://gitlab.com/a/b/pull/1",
    "widgets#12345",
    "12345",
    ""
  ].freeze

  def test_parses_pull_request_urls
    VALID.each do |url, (owner, repo, number)|
      assert_equal Trail::PrRef.new(owner: owner, repo: repo, number: number), Trail::PrRef.parse(url), url
    end
  end

  def test_refuses_non_pull_request_urls
    INVALID.each do |url|
      assert_raises(Trail::Error, url) { Trail::PrRef.parse(url) }
    end
  end

  def test_label_and_url
    pr = Trail::PrRef.parse("https://github.com/acme/widgets/pull/12345/files")

    assert_equal "widgets#12345", pr.label
    assert_equal "https://github.com/acme/widgets/pull/12345", pr.url
  end

  def test_round_trips_through_hash
    pr = Trail::PrRef.parse("https://github.com/acme/widgets/pull/12345")

    assert_equal pr, Trail::PrRef.from_h(JSON.parse(JSON.generate(pr.to_h)))
  end
end
