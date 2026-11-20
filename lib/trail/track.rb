module Trail
  class Track
    STATUSES = %w[active parked done].freeze
    ID_FORMAT = /\A[a-z0-9][a-z0-9-]*\z/

    attr_reader :id, :name, :status, :repos, :plans, :note, :note_at, :updated_at, :phases

    def self.from_h(hash)
      new(
        id: hash.fetch("id"),
        name: hash.fetch("name"),
        status: hash.fetch("status"),
        repos: hash.fetch("repos", []),
        plans: hash.fetch("plans", []),
        note: hash["note"],
        note_at: hash["note_at"],
        updated_at: hash["updated_at"],
        phases: hash.fetch("phases", []).map { |phase| Phase.from_h(phase) }
      )
    end

    def initialize(id:, name:, status: "active", repos: [], plans: [], note: nil, note_at: nil, updated_at: nil, phases: [])
      raise Error, "track id #{id.inspect} must be a lowercase slug, e.g. billing-api" unless ID_FORMAT.match?(id.to_s)
      raise Error, "track name can't be blank" if name.to_s.strip.empty?
      raise Error, "unknown track status #{status.inspect} (expected #{STATUSES.join(', ')})" unless STATUSES.include?(status)

      @id = id
      @name = name
      @status = status
      @repos = repos
      @plans = plans
      @note = note
      @note_at = note_at
      @updated_at = updated_at
      @phases = phases
    end

    def phase!(key)
      phases.find { |phase| phase.key == key } or raise Error, "track #{id} has no phase #{key.inspect}"
    end

    def add_phase(phase)
      raise Error, "track #{id} already has phase #{phase.key.inspect}" if phases.any? { |existing| existing.key == phase.key }

      phases << phase
    end

    def touch(time)
      @updated_at = time.iso8601
    end

    def to_h
      {
        "id" => id,
        "name" => name,
        "status" => status,
        "repos" => repos,
        "plans" => plans,
        "note" => note,
        "note_at" => note_at,
        "updated_at" => updated_at,
        "phases" => phases.map(&:to_h)
      }
    end
  end
end
