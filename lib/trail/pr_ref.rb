module Trail
  class PrRef < Data.define(:owner, :repo, :number)
    URL_FORMAT = %r{\Ahttps://github\.com/([\w.-]+)/([\w.-]+)/pull/(\d+)(?:[/?#].*)?\z}

    def self.parse(url)
      match = URL_FORMAT.match(url.to_s.strip)
      raise Error, "not a GitHub pull request URL: #{url.inspect}" unless match

      new(owner: match[1], repo: match[2], number: match[3].to_i)
    end

    def self.from_h(hash)
      Fields.record(hash, "pr")
      new(owner: hash.fetch("owner"), repo: hash.fetch("repo"), number: hash.fetch("number"))
    end

    def label
      "#{repo}##{number}"
    end

    def url
      "https://github.com/#{owner}/#{repo}/pull/#{number}"
    end

    def to_h
      { "owner" => owner, "repo" => repo, "number" => number }
    end
  end
end
