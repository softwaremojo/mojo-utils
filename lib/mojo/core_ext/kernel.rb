# frozen_string_literal: true

require 'active_support/core_ext/module/delegation'

module Kernel
  delegate :ruby_version, to: :Mojo
  delegate :chuck, to: :"Mojo::Chucker"
end
