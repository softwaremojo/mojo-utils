# frozen_string_literal: true

module Mojo
  module Shouter
    # Finite decimals render as "6.0" rather than inspect's "0.6e1". Infinity
    # and NaN have no JSON form, so they fall back to +to_s+.
    module Types
      refine BigDecimal do
        def __shout(*)
          finite? ? as_json : to_s
        end
      end
    end
  end
end
