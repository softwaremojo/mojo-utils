# frozen_string_literal: true

module Mojo
  module Shouter
    # Strings render quoted, so whitespace is visible. A string's JSON form is
    # a string, so without this Object's refinement would recurse forever.
    module Types
      refine String do
        def __shout(*)
          inspect
        end
      end
    end
  end
end
