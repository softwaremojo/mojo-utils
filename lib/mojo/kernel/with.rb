# frozen_string_literal: true

module Kernel
  private

  def with(o, &block)
    o.tap(&block)
  end
end
