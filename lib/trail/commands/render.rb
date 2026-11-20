module Trail
  module Commands
    class Render
      USAGE = "render"

      def self.build(argv, _context)
        Arguments.parse(argv, USAGE, arity: 0)
        new
      end

      def run(store)
        "rendered #{store.render}"
      end
    end
  end
end
