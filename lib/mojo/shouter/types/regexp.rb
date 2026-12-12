# frozen_string_literal: true

module Mojo
  module Shouter
    # Regexps render as +/literals/+ rather than the +(?m-ix:...)+ string their
    # JSON form gives.
    module Types
      refine Regexp do
        def __shout(*)
          inspect
        end
      end
    end
  end
end
