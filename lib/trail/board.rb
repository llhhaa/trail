module Trail
  class Board
    attr_reader :tracks

    def self.from_h(hash)
      version = Fields.record(hash, "trail.json").fetch("schema_version")
      raise Error, "trail.json has schema_version #{version}; this trail understands #{SCHEMA_VERSION}" unless version == SCHEMA_VERSION

      new(tracks: Fields.list(hash.fetch("tracks"), "tracks").map { |track| Track.from_h(track) })
    end

    def initialize(tracks: [])
      @tracks = tracks
    end

    def track!(id)
      tracks.find { |track| track.id == id } or raise Error, "no track #{id.inspect}"
    end

    def add_track(track)
      raise Error, "track #{track.id} already exists" if tracks.any? { |existing| existing.id == track.id }

      tracks << track
    end

    def remove_track(id)
      tracks.delete(track!(id))
    end

    def to_h
      { "schema_version" => SCHEMA_VERSION, "tracks" => tracks.map(&:to_h) }
    end
  end
end
