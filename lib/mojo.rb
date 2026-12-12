# frozen_string_literal: true

require 'active_support'
require 'active_support/core_ext'

require 'mojo/version'

# Mojo is a personal toolkit for poking at Ruby from a REPL. It started as a way
# to debug work codebases without adding anything to them, so everything here
# arrives through ~/.irbrc or ~/.pryrc rather than an application's Gemfile.
#
# Requiring +mojo+ loads only the core extensions. Require +mojo/console+ to
# also install the console helpers, the prompt and pretty printing.
#
# Active Support is loaded whole because the helpers lean on it throughout
# (+delegate+, +try+, +as_json+, +blank?+), and a REPL pays that cost once.
module Mojo
  module_function

  # The REPL's +main+ object. Console helpers are extended onto it rather than
  # mixed into Object, so they can be called bare at the prompt without
  # becoming methods on every object in the codebase being debugged.
  def top_level
    TOPLEVEL_BINDING.eval 'self'
  end
end

require 'mojo/core_ext/kernel'
require 'mojo/core_ext/nil_class'
require 'mojo/core_ext/object'
require 'mojo/dev_null'
require 'mojo/shouter'
require 'mojo/thread_pool'
require 'mojo/wrapper'
