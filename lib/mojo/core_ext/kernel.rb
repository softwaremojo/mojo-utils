# frozen_string_literal: true

module Kernel
  def chuck(mod)
    Mojo::Chucker.new(mod)
  end
end
