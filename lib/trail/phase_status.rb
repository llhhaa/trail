module Trail
  # How a phase status presents: its CSS modifier, the guide's status word, and the pioneer sprite.
  class PhaseStatus
    WORDS = { 'todo' => nil, 'active' => 'NOW', 'blocked' => 'BLOCKED', 'done' => 'Done', 'skipped' => 'Skipped' }.freeze

    attr_reader :status

    def self.for(status)
      new(status)
    end

    def initialize(status)
      raise Error, "unknown phase status #{status.inspect}" unless WORDS.key?(status)

      @status = status
    end

    def modifier
      "phase--#{status}"
    end

    def word
      WORDS.fetch(status)
    end

    def sprite
      Sprites.for(status)
    end
  end
end
