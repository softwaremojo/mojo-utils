# frozen_string_literal: true

require 'rake/testtask'
require 'rubocop/rake_task'

Rake::TestTask.new(:test) do |t|
  t.libs << 'lib'
  t.libs << 'test'
  t.pattern = 'test/**/test_*.rb'
  t.verbose = false
end

RuboCop::RakeTask.new :rubocop do |task|
  task.formatters = ['fuubar']
end

desc 'Default: run all tests and rubocop'
task default: %i[rubocop test]
