# frozen_string_literal: true

module Mojo
  module Shouter
    # Numbers are their own JSON form, so without this Object's refinement
    # would recurse forever.
    module Types
      refine Numeric do
        def __shout(*)
          inspect
        end
      end
    end
  end
end
