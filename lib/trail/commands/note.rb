module Trail
  module Commands
    class Note
      include Mutation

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

      def call(board)
        track = board.track!(@track_id)
        time = @now.call
        track.write_note(@text, time)
        track.touch(time)
        "#{track.id} note: #{track.note}"
      end
    end
  end
end
