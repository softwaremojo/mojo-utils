# frozen_string_literal: true

module Mojo
  module Shouter
    # false is its own JSON form, so without this Object's refinement would
    # recurse forever.
    module Types
      refine FalseClass do
        def __shout(*)
          inspect
        end
      end
    end
  end
end
