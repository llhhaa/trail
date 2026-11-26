module Trail
  module Commands
    class Note
      include TrackMutation

      USAGE = %(note TRACK "TEXT")

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 2)
        track_id, text = positionals
        new(track_id: track_id, text: text, now: context.now)
      end

      def initialize(track_id:, text:, now:)
        @track_id = track_id
        @text = text
        @now = now
      end

      def apply(track, time)
        track.write_note(@text, time)
        "#{track.id} note: #{track.note}"
      end
    end
  end
end
