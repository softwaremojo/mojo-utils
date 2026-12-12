# frozen_string_literal: true

module Mojo
  module Shouter
    # Modules render by name.
    module Types
      refine Module do
        def __shout(*)
          to_s
        end
      end
    end
  end
end
