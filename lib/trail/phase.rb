module Trail
  class Phase
    STATUSES = %w[todo active blocked done skipped].freeze

    attr_reader :key, :title, :status, :prs

    def self.from_h(hash)
      Fields.record(hash, "phase")
      new(
        key: hash.fetch("key"),
        title: hash.fetch("title"),
        status: hash.fetch("status"),
        prs: Fields.list(hash.fetch("prs", []), "prs").map { |pr| PrRef.from_h(pr) }
      )
    end

    def initialize(key:, title:, status: "todo", prs: [])
      raise Error, "phase key can't be blank" if key.to_s.strip.empty?

      @key = key.to_s
      @prs = prs
      self.title = title
      self.status = status
    end

    def title=(value)
      raise Error, "phase title can't be blank" if value.to_s.strip.empty?

      @title = value
    end

    def status=(value)
      unless STATUSES.include?(value)
        raise Error, "unknown phase status #{value.inspect} (expected #{STATUSES.join(', ')})"
      end

      @status = value
    end

    def active?
      status == "active"
    end

    def todo?
      status == "todo"
    end

    def add_pr(pr)
      return false if prs.include?(pr)

      prs << pr
      true
    end

    def remove_pr(pr)
      raise Error, "phase #{key} has no PR #{pr.label}" unless prs.delete(pr)
    end

    def to_h
      { "key" => key, "title" => title, "status" => status, "prs" => prs.map(&:to_h) }
    end
  end
end
