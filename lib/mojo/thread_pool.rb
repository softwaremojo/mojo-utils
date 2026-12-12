# frozen_string_literal: true

module Mojo
  # A fixed-size pool of threads for fanning out slow, IO-bound work from a
  # console session, such as API calls or file reads. Each worker tags its
  # thread with "pool:size:index" so a job can tell which pool and worker ran
  # it. +shutdown+ lets queued jobs finish before the workers exit.
  class ThreadPool
    def initialize(size)
      @size = size
      @jobs = Queue.new

      @pool = Array.new(@size) do |i|
        Thread.new do
          Thread.current[:id] = "#{__id__}:#{@size}:#{i}"

          catch(:exit) do
            loop do
              job, args = @jobs.pop
              job.call(*args)
            end
          end
        end
      end
    end

    def call(*args, &block)
      @jobs << [block, args]
    end

    def shutdown
      @size.times do
        call { throw :exit }
      end

      @pool.each(&:join)
    end
  end
end
