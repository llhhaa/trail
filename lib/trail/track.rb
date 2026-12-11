module Trail
  class Track
    STATUSES = %w[active parked done].freeze
    ROUTES = %w[main side].freeze
    RENAMED_ROUTES = { 'cutoff' => 'side' }.freeze
    ID_FORMAT = /\A[a-z0-9][a-z0-9-]*\z/
    NOTE_LIMIT = 160

    attr_reader :id, :name, :status, :route, :repos, :plans, :note, :note_at, :updated_at, :phases

    def self.from_h(hash)
      Fields.record(hash, 'track')
      route = hash.fetch('route', 'main')
      new(
        id: hash.fetch('id'),
        name: hash.fetch('name'),
        status: hash.fetch('status'),
        route: RENAMED_ROUTES.fetch(route, route),
        repos: Fields.list(hash.fetch('repos', []), 'repos'),
        plans: Fields.list(hash.fetch('plans', []), 'plans'),
        note: hash['note'],
        note_at: hash['note_at'],
        updated_at: hash['updated_at'],
        phases: Fields.list(hash.fetch('phases', []), 'phases').map { |phase| Phase.from_h(phase) }
      )
    end

    def initialize(id:, name:, status: 'active', route: 'main', repos: [], plans: [], note: nil,
                   note_at: nil, updated_at: nil, phases: [])
      unless ID_FORMAT.match?(id.to_s)
        raise Error,
              "track id #{id.inspect} must be a lowercase slug, e.g. billing-api"
      end

      @id = id
      @repos = repos
      @plans = plans
      @note = note
      @note_at = note_at
      @updated_at = updated_at
      @phases = phases
      self.name = name
      self.status = status
      self.route = route
    end

    def name=(value)
      raise Error, "track name can't be blank" if value.to_s.strip.empty?

      @name = value
    end

    def status=(value)
      unless STATUSES.include?(value)
        raise Error,
              "unknown track status #{value.inspect} (expected #{STATUSES.join(', ')})"
      end

      @status = value
    end

    def route=(value)
      raise Error, "track route #{value.inspect} is now #{RENAMED_ROUTES[value].inspect}" if RENAMED_ROUTES.key?(value)
      raise Error, "unknown track route #{value.inspect} (expected #{ROUTES.join(', ')})" unless ROUTES.include?(value)

      @route = value
    end

    def side?
      route == 'side'
    end

    def status_label
      side? ? "#{status}, #{route}" : status
    end

    def add_repos(new_repos)
      @repos |= new_repos
    end

    def add_plans(new_plans)
      @plans |= new_plans
    end

    def phase!(key)
      phases.find { |phase| phase.key == key } or raise Error, "track #{id} has no phase #{key.inspect}"
    end

    def add_phase(phase, after: nil)
      raise Error, "track #{id} already has phase #{phase.key.inspect}" if phases.any? do |existing|
        existing.key == phase.key
      end

      index = after ? phases.index(phase!(after)) + 1 : phases.size
      phases.insert(index, phase)
    end

    def planned_phases
      phases.reject { |phase| phase.status == 'skipped' }
    end

    def done_phases
      phases.select { |phase| phase.status == 'done' }
    end

    def remove_phase(key)
      phases.delete(phase!(key))
    end

    def advance
      finished = phases.select(&:active?)
      started = phases.find(&:todo?)
      raise Error, "track #{id} has no active or todo phase to advance" if finished.empty? && started.nil?

      finished.each { |phase| phase.status = 'done' }
      started&.status = 'active'
      [finished, started]
    end

    def write_note(text, time)
      note = text.to_s.strip
      raise Error, "note can't be blank" if note.empty?
      raise Error, 'note must be a single line' if note.include?("\n")
      raise Error, "note is #{note.length} characters; the limit is #{NOTE_LIMIT}" if note.length > NOTE_LIMIT

      @note = note
      @note_at = time.iso8601
    end

    def touch(time)
      @updated_at = time.iso8601
    end

    def to_h
      {
        'id' => id,
        'name' => name,
        'status' => status,
        'route' => route,
        'repos' => repos,
        'plans' => plans,
        'note' => note,
        'note_at' => note_at,
        'updated_at' => updated_at,
        'phases' => phases.map(&:to_h)
      }
    end
  end
end
