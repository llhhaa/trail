module Trail
  class Phase
    STATUSES = %w[todo active blocked done skipped].freeze

    attr_reader :key, :title, :status, :prs

    def self.from_h(hash)
      new(key: hash.fetch("key"), title: hash.fetch("title"), status: hash.fetch("status"), prs: hash.fetch("prs", []))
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

    def to_h
      { "key" => key, "title" => title, "status" => status, "prs" => prs }
    end
  end
end
