module Trail
  module Commands
    class TrackSet
      include TrackMutation

      USAGE = "track set ID [--name NAME] [--status active|parked|done] [--route main|cutoff] [--repo R]... [--plan PATH]..."

      def self.build(argv, context)
        positionals, options = Arguments.parse(argv, USAGE, arity: 1) do |opts, parsed|
          opts.on("--name NAME") { |value| parsed[:name] = value }
          opts.on("--status STATUS") { |value| parsed[:status] = value }
          opts.on("--route ROUTE") { |value| parsed[:route] = value }
          opts.on("--repo REPO") { |value| (parsed[:repos] ||= []) << value }
          opts.on("--plan PATH") { |value| (parsed[:plans] ||= []) << PlanPath.normalize(value) }
        end
        raise Error, "nothing to change; pass --name, --status, --route, --repo or --plan" if options.empty?

        new(id: positionals.first, now: context.now, **options)
      end

      def initialize(id:, now:, name: nil, status: nil, route: nil, repos: [], plans: [])
        @track_id = id
        @now = now
        @name = name
        @status = status
        @route = route
        @repos = repos
        @plans = plans
      end

      def apply(track, _time)
        track.name = @name if @name
        track.status = @status if @status
        track.route = @route if @route
        track.add_repos(@repos)
        track.add_plans(@plans)
        "#{track.id}: #{track.name} [#{track.status_label}]"
      end

      # Moving a track between routes reorganizes the board; it isn't progress on the track.
      def touches?
        [@name, @status].any? || @repos.any? || @plans.any?
      end
    end
  end
end
