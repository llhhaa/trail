module Trail
  # Copy that differs by skin, keyed by skin name. Html#say renders every skin's version; CSS shows the active one.
  module Labels
    COPY = {
      active: { 'pioneer' => 'On the trail', 'guide' => 'Active' },
      parked: { 'pioneer' => 'Camped', 'guide' => 'Parked' },
      done: { 'pioneer' => 'Arrived', 'guide' => 'Done' },
      main: { 'pioneer' => 'Main roads', 'guide' => 'Main' },
      side: { 'pioneer' => 'Passes & cutoffs', 'guide' => 'Side' },
      camp: { 'pioneer' => 'Waiting', 'guide' => 'RESUME HERE' },
      empty: { 'pioneer' => 'No tracks yet.', 'guide' => 'No tracks' }
    }.freeze

    def self.for(key)
      COPY.fetch(key.to_sym)
    end
  end
end
