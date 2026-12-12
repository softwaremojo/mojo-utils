# frozen_string_literal: true

module Mojo
  module Shouter
    # true is its own JSON form, so without this Object's refinement would
    # recurse forever.
    module Types
      refine TrueClass do
        def __shout(*)
          inspect
        end
      end
    end
  end
end
