module Trail
  # How a phase status presents: its CSS modifier, the guide's status word, and each skin's sprite.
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

    def sprites
      Skin.sprites_for(status)
    end
  end
end
