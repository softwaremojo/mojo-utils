# frozen_string_literal: true

# Lets the files that install console helpers say +top_level.extend+ without
# a Mojo prefix, and lets the prompts call +ruby_version+ from any context.
module Kernel
  delegate :ruby_version, :top_level, to: :Mojo
end
