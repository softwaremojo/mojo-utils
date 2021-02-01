# frozen_string_literal: true

# Hush some annoying warnings because Hirb code is old
{
  Hirb => %i[config],
  Hirb::View => %i[config enabled output_method]
}.each do |klass, ivars|
  ivars.each { |ivar| klass.instance_variable_set "@#{ivar}", nil }
end

Hirb.enable
Hirb::View.toggle_pager
