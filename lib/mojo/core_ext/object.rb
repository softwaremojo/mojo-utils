# frozen_string_literal: true

class Object
  def eigenclass
    class << self
      self
    end
  end

  def interesting_methods
    if self.class == Module
      (singleton_methods + instance_methods).uniq.sort
    else
      (public_methods - Object.methods).sort
    end
  end

  alias im interesting_methods

  def out(*args, &block)
    Mojo::Shouter::Shout.out self, *args, &block
  end

  alias shout out

  def tap_if(*args)
    if args.empty?
      yield self if self
      return self
    end

    case args[0]
    when Proc
      yield self if instance_exec(&args[0])
    when Symbol
      yield self if respond_to? args.first and public_send(*args)
    else
      yield self if args[0]
    end

    self
  end

  def tap_unless(*args)
    if args.empty?
      yield self unless self
      return self
    end

    case args[0]
    when Proc
      yield self unless instance_exec(&args[0])
    when Symbol
      yield self unless respond_to? args.first and public_send(*args)
    when nil, false
      yield self
    end

    self
  end
end
